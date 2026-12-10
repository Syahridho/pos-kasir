// This is a generated file - do not edit.
//
// Generated from pos/v1/work_schedule.proto.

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

@$core.Deprecated('Use workScheduleSettingsDescriptor instead')
const WorkScheduleSettings$json = {
  '1': 'WorkScheduleSettings',
  '2': [
    {'1': 'schedule_enabled', '3': 1, '4': 1, '5': 8, '10': 'scheduleEnabled'},
    {'1': 'holiday_enabled', '3': 2, '4': 1, '5': 8, '10': 'holidayEnabled'},
    {'1': 'swap_enabled', '3': 3, '4': 1, '5': 8, '10': 'swapEnabled'},
    {'1': 'leave_enabled', '3': 4, '4': 1, '5': 8, '10': 'leaveEnabled'},
  ],
};

/// Descriptor for `WorkScheduleSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List workScheduleSettingsDescriptor = $convert.base64Decode(
    'ChRXb3JrU2NoZWR1bGVTZXR0aW5ncxIpChBzY2hlZHVsZV9lbmFibGVkGAEgASgIUg9zY2hlZH'
    'VsZUVuYWJsZWQSJwoPaG9saWRheV9lbmFibGVkGAIgASgIUg5ob2xpZGF5RW5hYmxlZBIhCgxz'
    'd2FwX2VuYWJsZWQYAyABKAhSC3N3YXBFbmFibGVkEiMKDWxlYXZlX2VuYWJsZWQYBCABKAhSDG'
    'xlYXZlRW5hYmxlZA==');

@$core.Deprecated('Use getWorkScheduleSettingsRequestDescriptor instead')
const GetWorkScheduleSettingsRequest$json = {
  '1': 'GetWorkScheduleSettingsRequest',
};

/// Descriptor for `GetWorkScheduleSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWorkScheduleSettingsRequestDescriptor =
    $convert.base64Decode('Ch5HZXRXb3JrU2NoZWR1bGVTZXR0aW5nc1JlcXVlc3Q=');

@$core.Deprecated('Use getWorkScheduleSettingsResponseDescriptor instead')
const GetWorkScheduleSettingsResponse$json = {
  '1': 'GetWorkScheduleSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.WorkScheduleSettings',
      '10': 'settings'
    },
    {
      '1': 'pending_leave_count',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'pendingLeaveCount'
    },
    {
      '1': 'pending_swap_count',
      '3': 3,
      '4': 1,
      '5': 5,
      '10': 'pendingSwapCount'
    },
  ],
};

/// Descriptor for `GetWorkScheduleSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWorkScheduleSettingsResponseDescriptor =
    $convert.base64Decode(
        'Ch9HZXRXb3JrU2NoZWR1bGVTZXR0aW5nc1Jlc3BvbnNlEjgKCHNldHRpbmdzGAEgASgLMhwucG'
        '9zLnYxLldvcmtTY2hlZHVsZVNldHRpbmdzUghzZXR0aW5ncxIuChNwZW5kaW5nX2xlYXZlX2Nv'
        'dW50GAIgASgFUhFwZW5kaW5nTGVhdmVDb3VudBIsChJwZW5kaW5nX3N3YXBfY291bnQYAyABKA'
        'VSEHBlbmRpbmdTd2FwQ291bnQ=');

@$core.Deprecated('Use updateWorkScheduleSettingsRequestDescriptor instead')
const UpdateWorkScheduleSettingsRequest$json = {
  '1': 'UpdateWorkScheduleSettingsRequest',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.WorkScheduleSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `UpdateWorkScheduleSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateWorkScheduleSettingsRequestDescriptor =
    $convert.base64Decode(
        'CiFVcGRhdGVXb3JrU2NoZWR1bGVTZXR0aW5nc1JlcXVlc3QSOAoIc2V0dGluZ3MYASABKAsyHC'
        '5wb3MudjEuV29ya1NjaGVkdWxlU2V0dGluZ3NSCHNldHRpbmdz');

@$core.Deprecated('Use updateWorkScheduleSettingsResponseDescriptor instead')
const UpdateWorkScheduleSettingsResponse$json = {
  '1': 'UpdateWorkScheduleSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.WorkScheduleSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `UpdateWorkScheduleSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateWorkScheduleSettingsResponseDescriptor =
    $convert.base64Decode(
        'CiJVcGRhdGVXb3JrU2NoZWR1bGVTZXR0aW5nc1Jlc3BvbnNlEjgKCHNldHRpbmdzGAEgASgLMh'
        'wucG9zLnYxLldvcmtTY2hlZHVsZVNldHRpbmdzUghzZXR0aW5ncw==');

@$core.Deprecated('Use workShiftTemplateDescriptor instead')
const WorkShiftTemplate$json = {
  '1': 'WorkShiftTemplate',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'start_time', '3': 3, '4': 1, '5': 9, '10': 'startTime'},
    {'1': 'end_time', '3': 4, '4': 1, '5': 9, '10': 'endTime'},
    {'1': 'color', '3': 5, '4': 1, '5': 9, '10': 'color'},
    {'1': 'is_active', '3': 6, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `WorkShiftTemplate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List workShiftTemplateDescriptor = $convert.base64Decode(
    'ChFXb3JrU2hpZnRUZW1wbGF0ZRIOCgJpZBgBIAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbmFtZR'
    'IdCgpzdGFydF90aW1lGAMgASgJUglzdGFydFRpbWUSGQoIZW5kX3RpbWUYBCABKAlSB2VuZFRp'
    'bWUSFAoFY29sb3IYBSABKAlSBWNvbG9yEhsKCWlzX2FjdGl2ZRgGIAEoCFIIaXNBY3RpdmU=');

@$core.Deprecated('Use listWorkShiftTemplatesRequestDescriptor instead')
const ListWorkShiftTemplatesRequest$json = {
  '1': 'ListWorkShiftTemplatesRequest',
  '2': [
    {'1': 'only_active', '3': 1, '4': 1, '5': 8, '10': 'onlyActive'},
  ],
};

/// Descriptor for `ListWorkShiftTemplatesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWorkShiftTemplatesRequestDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0V29ya1NoaWZ0VGVtcGxhdGVzUmVxdWVzdBIfCgtvbmx5X2FjdGl2ZRgBIAEoCFIKb2'
        '5seUFjdGl2ZQ==');

@$core.Deprecated('Use listWorkShiftTemplatesResponseDescriptor instead')
const ListWorkShiftTemplatesResponse$json = {
  '1': 'ListWorkShiftTemplatesResponse',
  '2': [
    {
      '1': 'templates',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkShiftTemplate',
      '10': 'templates'
    },
  ],
};

/// Descriptor for `ListWorkShiftTemplatesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWorkShiftTemplatesResponseDescriptor =
    $convert.base64Decode(
        'Ch5MaXN0V29ya1NoaWZ0VGVtcGxhdGVzUmVzcG9uc2USNwoJdGVtcGxhdGVzGAEgAygLMhkucG'
        '9zLnYxLldvcmtTaGlmdFRlbXBsYXRlUgl0ZW1wbGF0ZXM=');

@$core.Deprecated('Use createWorkShiftTemplateRequestDescriptor instead')
const CreateWorkShiftTemplateRequest$json = {
  '1': 'CreateWorkShiftTemplateRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'start_time', '3': 2, '4': 1, '5': 9, '10': 'startTime'},
    {'1': 'end_time', '3': 3, '4': 1, '5': 9, '10': 'endTime'},
    {'1': 'color', '3': 4, '4': 1, '5': 9, '10': 'color'},
  ],
};

/// Descriptor for `CreateWorkShiftTemplateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWorkShiftTemplateRequestDescriptor =
    $convert.base64Decode(
        'Ch5DcmVhdGVXb3JrU2hpZnRUZW1wbGF0ZVJlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZRIdCg'
        'pzdGFydF90aW1lGAIgASgJUglzdGFydFRpbWUSGQoIZW5kX3RpbWUYAyABKAlSB2VuZFRpbWUS'
        'FAoFY29sb3IYBCABKAlSBWNvbG9y');

@$core.Deprecated('Use createWorkShiftTemplateResponseDescriptor instead')
const CreateWorkShiftTemplateResponse$json = {
  '1': 'CreateWorkShiftTemplateResponse',
  '2': [
    {
      '1': 'template',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.WorkShiftTemplate',
      '10': 'template'
    },
  ],
};

/// Descriptor for `CreateWorkShiftTemplateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWorkShiftTemplateResponseDescriptor =
    $convert.base64Decode(
        'Ch9DcmVhdGVXb3JrU2hpZnRUZW1wbGF0ZVJlc3BvbnNlEjUKCHRlbXBsYXRlGAEgASgLMhkucG'
        '9zLnYxLldvcmtTaGlmdFRlbXBsYXRlUgh0ZW1wbGF0ZQ==');

@$core.Deprecated('Use updateWorkShiftTemplateRequestDescriptor instead')
const UpdateWorkShiftTemplateRequest$json = {
  '1': 'UpdateWorkShiftTemplateRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'start_time', '3': 3, '4': 1, '5': 9, '10': 'startTime'},
    {'1': 'end_time', '3': 4, '4': 1, '5': 9, '10': 'endTime'},
    {'1': 'color', '3': 5, '4': 1, '5': 9, '10': 'color'},
    {'1': 'is_active', '3': 6, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `UpdateWorkShiftTemplateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateWorkShiftTemplateRequestDescriptor =
    $convert.base64Decode(
        'Ch5VcGRhdGVXb3JrU2hpZnRUZW1wbGF0ZVJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhIKBG5hbW'
        'UYAiABKAlSBG5hbWUSHQoKc3RhcnRfdGltZRgDIAEoCVIJc3RhcnRUaW1lEhkKCGVuZF90aW1l'
        'GAQgASgJUgdlbmRUaW1lEhQKBWNvbG9yGAUgASgJUgVjb2xvchIbCglpc19hY3RpdmUYBiABKA'
        'hSCGlzQWN0aXZl');

@$core.Deprecated('Use updateWorkShiftTemplateResponseDescriptor instead')
const UpdateWorkShiftTemplateResponse$json = {
  '1': 'UpdateWorkShiftTemplateResponse',
  '2': [
    {
      '1': 'template',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.WorkShiftTemplate',
      '10': 'template'
    },
  ],
};

/// Descriptor for `UpdateWorkShiftTemplateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateWorkShiftTemplateResponseDescriptor =
    $convert.base64Decode(
        'Ch9VcGRhdGVXb3JrU2hpZnRUZW1wbGF0ZVJlc3BvbnNlEjUKCHRlbXBsYXRlGAEgASgLMhkucG'
        '9zLnYxLldvcmtTaGlmdFRlbXBsYXRlUgh0ZW1wbGF0ZQ==');

@$core.Deprecated('Use workEmployeeItemDescriptor instead')
const WorkEmployeeItem$json = {
  '1': 'WorkEmployeeItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `WorkEmployeeItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List workEmployeeItemDescriptor = $convert.base64Decode(
    'ChBXb3JrRW1wbG95ZWVJdGVtEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEh'
    'YKBnN0YXR1cxgDIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use workScheduleEntryDescriptor instead')
const WorkScheduleEntry$json = {
  '1': 'WorkScheduleEntry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'employee_id', '3': 2, '4': 1, '5': 9, '10': 'employeeId'},
    {'1': 'employee_name', '3': 3, '4': 1, '5': 9, '10': 'employeeName'},
    {'1': 'employee_status', '3': 4, '4': 1, '5': 9, '10': 'employeeStatus'},
    {'1': 'date', '3': 5, '4': 1, '5': 9, '10': 'date'},
    {'1': 'template_id', '3': 6, '4': 1, '5': 9, '10': 'templateId'},
    {'1': 'kind', '3': 7, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'leave_request_id', '3': 8, '4': 1, '5': 9, '10': 'leaveRequestId'},
    {'1': 'leave_type', '3': 9, '4': 1, '5': 9, '10': 'leaveType'},
    {'1': 'template_name', '3': 10, '4': 1, '5': 9, '10': 'templateName'},
    {'1': 'template_color', '3': 11, '4': 1, '5': 9, '10': 'templateColor'},
    {
      '1': 'template_start_time',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'templateStartTime'
    },
    {
      '1': 'template_end_time',
      '3': 13,
      '4': 1,
      '5': 9,
      '10': 'templateEndTime'
    },
  ],
};

/// Descriptor for `WorkScheduleEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List workScheduleEntryDescriptor = $convert.base64Decode(
    'ChFXb3JrU2NoZWR1bGVFbnRyeRIOCgJpZBgBIAEoCVICaWQSHwoLZW1wbG95ZWVfaWQYAiABKA'
    'lSCmVtcGxveWVlSWQSIwoNZW1wbG95ZWVfbmFtZRgDIAEoCVIMZW1wbG95ZWVOYW1lEicKD2Vt'
    'cGxveWVlX3N0YXR1cxgEIAEoCVIOZW1wbG95ZWVTdGF0dXMSEgoEZGF0ZRgFIAEoCVIEZGF0ZR'
    'IfCgt0ZW1wbGF0ZV9pZBgGIAEoCVIKdGVtcGxhdGVJZBISCgRraW5kGAcgASgJUgRraW5kEigK'
    'EGxlYXZlX3JlcXVlc3RfaWQYCCABKAlSDmxlYXZlUmVxdWVzdElkEh0KCmxlYXZlX3R5cGUYCS'
    'ABKAlSCWxlYXZlVHlwZRIjCg10ZW1wbGF0ZV9uYW1lGAogASgJUgx0ZW1wbGF0ZU5hbWUSJQoO'
    'dGVtcGxhdGVfY29sb3IYCyABKAlSDXRlbXBsYXRlQ29sb3ISLgoTdGVtcGxhdGVfc3RhcnRfdG'
    'ltZRgMIAEoCVIRdGVtcGxhdGVTdGFydFRpbWUSKgoRdGVtcGxhdGVfZW5kX3RpbWUYDSABKAlS'
    'D3RlbXBsYXRlRW5kVGltZQ==');

@$core.Deprecated('Use workHolidayDescriptor instead')
const WorkHoliday$json = {
  '1': 'WorkHoliday',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'note', '3': 4, '4': 1, '5': 9, '10': 'note'},
    {'1': 'repeat_yearly', '3': 5, '4': 1, '5': 8, '10': 'repeatYearly'},
  ],
};

/// Descriptor for `WorkHoliday`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List workHolidayDescriptor = $convert.base64Decode(
    'CgtXb3JrSG9saWRheRIOCgJpZBgBIAEoCVICaWQSEgoEZGF0ZRgCIAEoCVIEZGF0ZRISCgRuYW'
    '1lGAMgASgJUgRuYW1lEhIKBG5vdGUYBCABKAlSBG5vdGUSIwoNcmVwZWF0X3llYXJseRgFIAEo'
    'CFIMcmVwZWF0WWVhcmx5');

@$core.Deprecated('Use listWorkSchedulesRequestDescriptor instead')
const ListWorkSchedulesRequest$json = {
  '1': 'ListWorkSchedulesRequest',
  '2': [
    {'1': 'from_date', '3': 1, '4': 1, '5': 9, '10': 'fromDate'},
    {'1': 'to_date', '3': 2, '4': 1, '5': 9, '10': 'toDate'},
  ],
};

/// Descriptor for `ListWorkSchedulesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWorkSchedulesRequestDescriptor =
    $convert.base64Decode(
        'ChhMaXN0V29ya1NjaGVkdWxlc1JlcXVlc3QSGwoJZnJvbV9kYXRlGAEgASgJUghmcm9tRGF0ZR'
        'IXCgd0b19kYXRlGAIgASgJUgZ0b0RhdGU=');

@$core.Deprecated('Use listWorkSchedulesResponseDescriptor instead')
const ListWorkSchedulesResponse$json = {
  '1': 'ListWorkSchedulesResponse',
  '2': [
    {
      '1': 'employees',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkEmployeeItem',
      '10': 'employees'
    },
    {
      '1': 'schedules',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkScheduleEntry',
      '10': 'schedules'
    },
    {
      '1': 'holidays',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkHoliday',
      '10': 'holidays'
    },
  ],
};

/// Descriptor for `ListWorkSchedulesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWorkSchedulesResponseDescriptor = $convert.base64Decode(
    'ChlMaXN0V29ya1NjaGVkdWxlc1Jlc3BvbnNlEjYKCWVtcGxveWVlcxgBIAMoCzIYLnBvcy52MS'
    '5Xb3JrRW1wbG95ZWVJdGVtUgllbXBsb3llZXMSNwoJc2NoZWR1bGVzGAIgAygLMhkucG9zLnYx'
    'LldvcmtTY2hlZHVsZUVudHJ5UglzY2hlZHVsZXMSLwoIaG9saWRheXMYAyADKAsyEy5wb3Mudj'
    'EuV29ya0hvbGlkYXlSCGhvbGlkYXlz');

@$core.Deprecated('Use workScheduleMutationDescriptor instead')
const WorkScheduleMutation$json = {
  '1': 'WorkScheduleMutation',
  '2': [
    {'1': 'employee_id', '3': 1, '4': 1, '5': 9, '10': 'employeeId'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {'1': 'kind', '3': 3, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'template_id', '3': 4, '4': 1, '5': 9, '10': 'templateId'},
  ],
};

/// Descriptor for `WorkScheduleMutation`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List workScheduleMutationDescriptor = $convert.base64Decode(
    'ChRXb3JrU2NoZWR1bGVNdXRhdGlvbhIfCgtlbXBsb3llZV9pZBgBIAEoCVIKZW1wbG95ZWVJZB'
    'ISCgRkYXRlGAIgASgJUgRkYXRlEhIKBGtpbmQYAyABKAlSBGtpbmQSHwoLdGVtcGxhdGVfaWQY'
    'BCABKAlSCnRlbXBsYXRlSWQ=');

@$core.Deprecated('Use upsertWorkSchedulesRequestDescriptor instead')
const UpsertWorkSchedulesRequest$json = {
  '1': 'UpsertWorkSchedulesRequest',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkScheduleMutation',
      '10': 'items'
    },
  ],
};

/// Descriptor for `UpsertWorkSchedulesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List upsertWorkSchedulesRequestDescriptor =
    $convert.base64Decode(
        'ChpVcHNlcnRXb3JrU2NoZWR1bGVzUmVxdWVzdBIyCgVpdGVtcxgBIAMoCzIcLnBvcy52MS5Xb3'
        'JrU2NoZWR1bGVNdXRhdGlvblIFaXRlbXM=');

@$core.Deprecated('Use upsertWorkSchedulesResponseDescriptor instead')
const UpsertWorkSchedulesResponse$json = {
  '1': 'UpsertWorkSchedulesResponse',
  '2': [
    {
      '1': 'schedules',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkScheduleEntry',
      '10': 'schedules'
    },
    {'1': 'warnings', '3': 2, '4': 3, '5': 9, '10': 'warnings'},
  ],
};

/// Descriptor for `UpsertWorkSchedulesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List upsertWorkSchedulesResponseDescriptor =
    $convert.base64Decode(
        'ChtVcHNlcnRXb3JrU2NoZWR1bGVzUmVzcG9uc2USNwoJc2NoZWR1bGVzGAEgAygLMhkucG9zLn'
        'YxLldvcmtTY2hlZHVsZUVudHJ5UglzY2hlZHVsZXMSGgoId2FybmluZ3MYAiADKAlSCHdhcm5p'
        'bmdz');

@$core.Deprecated('Use copyLastWeekSchedulesRequestDescriptor instead')
const CopyLastWeekSchedulesRequest$json = {
  '1': 'CopyLastWeekSchedulesRequest',
  '2': [
    {'1': 'target_from_date', '3': 1, '4': 1, '5': 9, '10': 'targetFromDate'},
  ],
};

/// Descriptor for `CopyLastWeekSchedulesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List copyLastWeekSchedulesRequestDescriptor =
    $convert.base64Decode(
        'ChxDb3B5TGFzdFdlZWtTY2hlZHVsZXNSZXF1ZXN0EigKEHRhcmdldF9mcm9tX2RhdGUYASABKA'
        'lSDnRhcmdldEZyb21EYXRl');

@$core.Deprecated('Use copyLastWeekSchedulesResponseDescriptor instead')
const CopyLastWeekSchedulesResponse$json = {
  '1': 'CopyLastWeekSchedulesResponse',
  '2': [
    {'1': 'copied_count', '3': 1, '4': 1, '5': 5, '10': 'copiedCount'},
    {'1': 'skipped_count', '3': 2, '4': 1, '5': 5, '10': 'skippedCount'},
  ],
};

/// Descriptor for `CopyLastWeekSchedulesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List copyLastWeekSchedulesResponseDescriptor =
    $convert.base64Decode(
        'Ch1Db3B5TGFzdFdlZWtTY2hlZHVsZXNSZXNwb25zZRIhCgxjb3BpZWRfY291bnQYASABKAVSC2'
        'NvcGllZENvdW50EiMKDXNraXBwZWRfY291bnQYAiABKAVSDHNraXBwZWRDb3VudA==');

@$core.Deprecated('Use listWorkHolidaysRequestDescriptor instead')
const ListWorkHolidaysRequest$json = {
  '1': 'ListWorkHolidaysRequest',
  '2': [
    {'1': 'year', '3': 1, '4': 1, '5': 5, '10': 'year'},
  ],
};

/// Descriptor for `ListWorkHolidaysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWorkHolidaysRequestDescriptor =
    $convert.base64Decode(
        'ChdMaXN0V29ya0hvbGlkYXlzUmVxdWVzdBISCgR5ZWFyGAEgASgFUgR5ZWFy');

@$core.Deprecated('Use listWorkHolidaysResponseDescriptor instead')
const ListWorkHolidaysResponse$json = {
  '1': 'ListWorkHolidaysResponse',
  '2': [
    {
      '1': 'holidays',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkHoliday',
      '10': 'holidays'
    },
  ],
};

/// Descriptor for `ListWorkHolidaysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listWorkHolidaysResponseDescriptor =
    $convert.base64Decode(
        'ChhMaXN0V29ya0hvbGlkYXlzUmVzcG9uc2USLwoIaG9saWRheXMYASADKAsyEy5wb3MudjEuV2'
        '9ya0hvbGlkYXlSCGhvbGlkYXlz');

@$core.Deprecated('Use createWorkHolidayRequestDescriptor instead')
const CreateWorkHolidayRequest$json = {
  '1': 'CreateWorkHolidayRequest',
  '2': [
    {'1': 'date', '3': 1, '4': 1, '5': 9, '10': 'date'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
    {'1': 'repeat_yearly', '3': 4, '4': 1, '5': 8, '10': 'repeatYearly'},
  ],
};

/// Descriptor for `CreateWorkHolidayRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWorkHolidayRequestDescriptor = $convert.base64Decode(
    'ChhDcmVhdGVXb3JrSG9saWRheVJlcXVlc3QSEgoEZGF0ZRgBIAEoCVIEZGF0ZRISCgRuYW1lGA'
    'IgASgJUgRuYW1lEhIKBG5vdGUYAyABKAlSBG5vdGUSIwoNcmVwZWF0X3llYXJseRgEIAEoCFIM'
    'cmVwZWF0WWVhcmx5');

@$core.Deprecated('Use createWorkHolidayResponseDescriptor instead')
const CreateWorkHolidayResponse$json = {
  '1': 'CreateWorkHolidayResponse',
  '2': [
    {
      '1': 'holiday',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.WorkHoliday',
      '10': 'holiday'
    },
  ],
};

/// Descriptor for `CreateWorkHolidayResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWorkHolidayResponseDescriptor =
    $convert.base64Decode(
        'ChlDcmVhdGVXb3JrSG9saWRheVJlc3BvbnNlEi0KB2hvbGlkYXkYASABKAsyEy5wb3MudjEuV2'
        '9ya0hvbGlkYXlSB2hvbGlkYXk=');

@$core.Deprecated('Use updateWorkHolidayRequestDescriptor instead')
const UpdateWorkHolidayRequest$json = {
  '1': 'UpdateWorkHolidayRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'note', '3': 4, '4': 1, '5': 9, '10': 'note'},
    {'1': 'repeat_yearly', '3': 5, '4': 1, '5': 8, '10': 'repeatYearly'},
  ],
};

/// Descriptor for `UpdateWorkHolidayRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateWorkHolidayRequestDescriptor = $convert.base64Decode(
    'ChhVcGRhdGVXb3JrSG9saWRheVJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhIKBGRhdGUYAiABKA'
    'lSBGRhdGUSEgoEbmFtZRgDIAEoCVIEbmFtZRISCgRub3RlGAQgASgJUgRub3RlEiMKDXJlcGVh'
    'dF95ZWFybHkYBSABKAhSDHJlcGVhdFllYXJseQ==');

@$core.Deprecated('Use updateWorkHolidayResponseDescriptor instead')
const UpdateWorkHolidayResponse$json = {
  '1': 'UpdateWorkHolidayResponse',
  '2': [
    {
      '1': 'holiday',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.WorkHoliday',
      '10': 'holiday'
    },
  ],
};

/// Descriptor for `UpdateWorkHolidayResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateWorkHolidayResponseDescriptor =
    $convert.base64Decode(
        'ChlVcGRhdGVXb3JrSG9saWRheVJlc3BvbnNlEi0KB2hvbGlkYXkYASABKAsyEy5wb3MudjEuV2'
        '9ya0hvbGlkYXlSB2hvbGlkYXk=');

@$core.Deprecated('Use deleteWorkHolidayRequestDescriptor instead')
const DeleteWorkHolidayRequest$json = {
  '1': 'DeleteWorkHolidayRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteWorkHolidayRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteWorkHolidayRequestDescriptor = $convert
    .base64Decode('ChhEZWxldGVXb3JrSG9saWRheVJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use deleteWorkHolidayResponseDescriptor instead')
const DeleteWorkHolidayResponse$json = {
  '1': 'DeleteWorkHolidayResponse',
};

/// Descriptor for `DeleteWorkHolidayResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteWorkHolidayResponseDescriptor =
    $convert.base64Decode('ChlEZWxldGVXb3JrSG9saWRheVJlc3BvbnNl');

@$core.Deprecated('Use leaveRequestItemDescriptor instead')
const LeaveRequestItem$json = {
  '1': 'LeaveRequestItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'employee_id', '3': 2, '4': 1, '5': 9, '10': 'employeeId'},
    {'1': 'employee_name', '3': 3, '4': 1, '5': 9, '10': 'employeeName'},
    {'1': 'type', '3': 4, '4': 1, '5': 9, '10': 'type'},
    {'1': 'start_date', '3': 5, '4': 1, '5': 9, '10': 'startDate'},
    {'1': 'end_date', '3': 6, '4': 1, '5': 9, '10': 'endDate'},
    {'1': 'reason', '3': 7, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'attachment_url', '3': 8, '4': 1, '5': 9, '10': 'attachmentUrl'},
    {'1': 'status', '3': 9, '4': 1, '5': 9, '10': 'status'},
    {'1': 'created_by', '3': 10, '4': 1, '5': 9, '10': 'createdBy'},
    {'1': 'reviewed_by_name', '3': 11, '4': 1, '5': 9, '10': 'reviewedByName'},
    {'1': 'review_note', '3': 12, '4': 1, '5': 9, '10': 'reviewNote'},
    {'1': 'reviewed_at', '3': 13, '4': 1, '5': 9, '10': 'reviewedAt'},
    {'1': 'created_at', '3': 14, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `LeaveRequestItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveRequestItemDescriptor = $convert.base64Decode(
    'ChBMZWF2ZVJlcXVlc3RJdGVtEg4KAmlkGAEgASgJUgJpZBIfCgtlbXBsb3llZV9pZBgCIAEoCV'
    'IKZW1wbG95ZWVJZBIjCg1lbXBsb3llZV9uYW1lGAMgASgJUgxlbXBsb3llZU5hbWUSEgoEdHlw'
    'ZRgEIAEoCVIEdHlwZRIdCgpzdGFydF9kYXRlGAUgASgJUglzdGFydERhdGUSGQoIZW5kX2RhdG'
    'UYBiABKAlSB2VuZERhdGUSFgoGcmVhc29uGAcgASgJUgZyZWFzb24SJQoOYXR0YWNobWVudF91'
    'cmwYCCABKAlSDWF0dGFjaG1lbnRVcmwSFgoGc3RhdHVzGAkgASgJUgZzdGF0dXMSHQoKY3JlYX'
    'RlZF9ieRgKIAEoCVIJY3JlYXRlZEJ5EigKEHJldmlld2VkX2J5X25hbWUYCyABKAlSDnJldmll'
    'd2VkQnlOYW1lEh8KC3Jldmlld19ub3RlGAwgASgJUgpyZXZpZXdOb3RlEh8KC3Jldmlld2VkX2'
    'F0GA0gASgJUgpyZXZpZXdlZEF0Eh0KCmNyZWF0ZWRfYXQYDiABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use listLeaveRequestsRequestDescriptor instead')
const ListLeaveRequestsRequest$json = {
  '1': 'ListLeaveRequestsRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `ListLeaveRequestsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listLeaveRequestsRequestDescriptor =
    $convert.base64Decode(
        'ChhMaXN0TGVhdmVSZXF1ZXN0c1JlcXVlc3QSFgoGc3RhdHVzGAEgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use listLeaveRequestsResponseDescriptor instead')
const ListLeaveRequestsResponse$json = {
  '1': 'ListLeaveRequestsResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.LeaveRequestItem',
      '10': 'items'
    },
  ],
};

/// Descriptor for `ListLeaveRequestsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listLeaveRequestsResponseDescriptor =
    $convert.base64Decode(
        'ChlMaXN0TGVhdmVSZXF1ZXN0c1Jlc3BvbnNlEi4KBWl0ZW1zGAEgAygLMhgucG9zLnYxLkxlYX'
        'ZlUmVxdWVzdEl0ZW1SBWl0ZW1z');

@$core.Deprecated('Use createLeaveRequestRequestDescriptor instead')
const CreateLeaveRequestRequest$json = {
  '1': 'CreateLeaveRequestRequest',
  '2': [
    {'1': 'employee_id', '3': 1, '4': 1, '5': 9, '10': 'employeeId'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'start_date', '3': 3, '4': 1, '5': 9, '10': 'startDate'},
    {'1': 'end_date', '3': 4, '4': 1, '5': 9, '10': 'endDate'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'attachment_url', '3': 6, '4': 1, '5': 9, '10': 'attachmentUrl'},
  ],
};

/// Descriptor for `CreateLeaveRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createLeaveRequestRequestDescriptor = $convert.base64Decode(
    'ChlDcmVhdGVMZWF2ZVJlcXVlc3RSZXF1ZXN0Eh8KC2VtcGxveWVlX2lkGAEgASgJUgplbXBsb3'
    'llZUlkEhIKBHR5cGUYAiABKAlSBHR5cGUSHQoKc3RhcnRfZGF0ZRgDIAEoCVIJc3RhcnREYXRl'
    'EhkKCGVuZF9kYXRlGAQgASgJUgdlbmREYXRlEhYKBnJlYXNvbhgFIAEoCVIGcmVhc29uEiUKDm'
    'F0dGFjaG1lbnRfdXJsGAYgASgJUg1hdHRhY2htZW50VXJs');

@$core.Deprecated('Use createLeaveRequestResponseDescriptor instead')
const CreateLeaveRequestResponse$json = {
  '1': 'CreateLeaveRequestResponse',
  '2': [
    {
      '1': 'item',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.LeaveRequestItem',
      '10': 'item'
    },
  ],
};

/// Descriptor for `CreateLeaveRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createLeaveRequestResponseDescriptor =
    $convert.base64Decode(
        'ChpDcmVhdGVMZWF2ZVJlcXVlc3RSZXNwb25zZRIsCgRpdGVtGAEgASgLMhgucG9zLnYxLkxlYX'
        'ZlUmVxdWVzdEl0ZW1SBGl0ZW0=');

@$core.Deprecated('Use cancelLeaveRequestRequestDescriptor instead')
const CancelLeaveRequestRequest$json = {
  '1': 'CancelLeaveRequestRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `CancelLeaveRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelLeaveRequestRequestDescriptor =
    $convert.base64Decode(
        'ChlDYW5jZWxMZWF2ZVJlcXVlc3RSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use cancelLeaveRequestResponseDescriptor instead')
const CancelLeaveRequestResponse$json = {
  '1': 'CancelLeaveRequestResponse',
  '2': [
    {
      '1': 'item',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.LeaveRequestItem',
      '10': 'item'
    },
  ],
};

/// Descriptor for `CancelLeaveRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelLeaveRequestResponseDescriptor =
    $convert.base64Decode(
        'ChpDYW5jZWxMZWF2ZVJlcXVlc3RSZXNwb25zZRIsCgRpdGVtGAEgASgLMhgucG9zLnYxLkxlYX'
        'ZlUmVxdWVzdEl0ZW1SBGl0ZW0=');

@$core.Deprecated('Use reviewLeaveRequestRequestDescriptor instead')
const ReviewLeaveRequestRequest$json = {
  '1': 'ReviewLeaveRequestRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'note', '3': 2, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `ReviewLeaveRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewLeaveRequestRequestDescriptor =
    $convert.base64Decode(
        'ChlSZXZpZXdMZWF2ZVJlcXVlc3RSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBISCgRub3RlGAIgAS'
        'gJUgRub3Rl');

@$core.Deprecated('Use reviewLeaveRequestResponseDescriptor instead')
const ReviewLeaveRequestResponse$json = {
  '1': 'ReviewLeaveRequestResponse',
  '2': [
    {
      '1': 'item',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.LeaveRequestItem',
      '10': 'item'
    },
  ],
};

/// Descriptor for `ReviewLeaveRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewLeaveRequestResponseDescriptor =
    $convert.base64Decode(
        'ChpSZXZpZXdMZWF2ZVJlcXVlc3RSZXNwb25zZRIsCgRpdGVtGAEgASgLMhgucG9zLnYxLkxlYX'
        'ZlUmVxdWVzdEl0ZW1SBGl0ZW0=');

@$core.Deprecated('Use leaveSummaryRowDescriptor instead')
const LeaveSummaryRow$json = {
  '1': 'LeaveSummaryRow',
  '2': [
    {'1': 'employee_id', '3': 1, '4': 1, '5': 9, '10': 'employeeId'},
    {'1': 'employee_name', '3': 2, '4': 1, '5': 9, '10': 'employeeName'},
    {'1': 'cuti_days', '3': 3, '4': 1, '5': 5, '10': 'cutiDays'},
    {'1': 'izin_days', '3': 4, '4': 1, '5': 5, '10': 'izinDays'},
    {'1': 'sakit_days', '3': 5, '4': 1, '5': 5, '10': 'sakitDays'},
    {'1': 'total_days', '3': 6, '4': 1, '5': 5, '10': 'totalDays'},
  ],
};

/// Descriptor for `LeaveSummaryRow`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveSummaryRowDescriptor = $convert.base64Decode(
    'Cg9MZWF2ZVN1bW1hcnlSb3cSHwoLZW1wbG95ZWVfaWQYASABKAlSCmVtcGxveWVlSWQSIwoNZW'
    '1wbG95ZWVfbmFtZRgCIAEoCVIMZW1wbG95ZWVOYW1lEhsKCWN1dGlfZGF5cxgDIAEoBVIIY3V0'
    'aURheXMSGwoJaXppbl9kYXlzGAQgASgFUghpemluRGF5cxIdCgpzYWtpdF9kYXlzGAUgASgFUg'
    'lzYWtpdERheXMSHQoKdG90YWxfZGF5cxgGIAEoBVIJdG90YWxEYXlz');

@$core.Deprecated('Use getLeaveSummaryRequestDescriptor instead')
const GetLeaveSummaryRequest$json = {
  '1': 'GetLeaveSummaryRequest',
  '2': [
    {'1': 'year', '3': 1, '4': 1, '5': 5, '10': 'year'},
    {'1': 'month', '3': 2, '4': 1, '5': 5, '10': 'month'},
  ],
};

/// Descriptor for `GetLeaveSummaryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getLeaveSummaryRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRMZWF2ZVN1bW1hcnlSZXF1ZXN0EhIKBHllYXIYASABKAVSBHllYXISFAoFbW9udGgYAi'
        'ABKAVSBW1vbnRo');

@$core.Deprecated('Use getLeaveSummaryResponseDescriptor instead')
const GetLeaveSummaryResponse$json = {
  '1': 'GetLeaveSummaryResponse',
  '2': [
    {
      '1': 'rows',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.LeaveSummaryRow',
      '10': 'rows'
    },
  ],
};

/// Descriptor for `GetLeaveSummaryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getLeaveSummaryResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRMZWF2ZVN1bW1hcnlSZXNwb25zZRIrCgRyb3dzGAEgAygLMhcucG9zLnYxLkxlYXZlU3'
        'VtbWFyeVJvd1IEcm93cw==');

@$core.Deprecated('Use shiftSwapRequestItemDescriptor instead')
const ShiftSwapRequestItem$json = {
  '1': 'ShiftSwapRequestItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'requester_id', '3': 2, '4': 1, '5': 9, '10': 'requesterId'},
    {'1': 'requester_name', '3': 3, '4': 1, '5': 9, '10': 'requesterName'},
    {'1': 'target_id', '3': 4, '4': 1, '5': 9, '10': 'targetId'},
    {'1': 'target_name', '3': 5, '4': 1, '5': 9, '10': 'targetName'},
    {'1': 'date', '3': 6, '4': 1, '5': 9, '10': 'date'},
    {
      '1': 'requester_schedule_id',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'requesterScheduleId'
    },
    {
      '1': 'target_schedule_id',
      '3': 8,
      '4': 1,
      '5': 9,
      '10': 'targetScheduleId'
    },
    {
      '1': 'requester_shift_name',
      '3': 9,
      '4': 1,
      '5': 9,
      '10': 'requesterShiftName'
    },
    {
      '1': 'requester_shift_color',
      '3': 10,
      '4': 1,
      '5': 9,
      '10': 'requesterShiftColor'
    },
    {
      '1': 'target_shift_name',
      '3': 11,
      '4': 1,
      '5': 9,
      '10': 'targetShiftName'
    },
    {
      '1': 'target_shift_color',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'targetShiftColor'
    },
    {'1': 'reason', '3': 13, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'status', '3': 14, '4': 1, '5': 9, '10': 'status'},
    {'1': 'review_note', '3': 15, '4': 1, '5': 9, '10': 'reviewNote'},
    {'1': 'created_at', '3': 16, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `ShiftSwapRequestItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shiftSwapRequestItemDescriptor = $convert.base64Decode(
    'ChRTaGlmdFN3YXBSZXF1ZXN0SXRlbRIOCgJpZBgBIAEoCVICaWQSIQoMcmVxdWVzdGVyX2lkGA'
    'IgASgJUgtyZXF1ZXN0ZXJJZBIlCg5yZXF1ZXN0ZXJfbmFtZRgDIAEoCVINcmVxdWVzdGVyTmFt'
    'ZRIbCgl0YXJnZXRfaWQYBCABKAlSCHRhcmdldElkEh8KC3RhcmdldF9uYW1lGAUgASgJUgp0YX'
    'JnZXROYW1lEhIKBGRhdGUYBiABKAlSBGRhdGUSMgoVcmVxdWVzdGVyX3NjaGVkdWxlX2lkGAcg'
    'ASgJUhNyZXF1ZXN0ZXJTY2hlZHVsZUlkEiwKEnRhcmdldF9zY2hlZHVsZV9pZBgIIAEoCVIQdG'
    'FyZ2V0U2NoZWR1bGVJZBIwChRyZXF1ZXN0ZXJfc2hpZnRfbmFtZRgJIAEoCVIScmVxdWVzdGVy'
    'U2hpZnROYW1lEjIKFXJlcXVlc3Rlcl9zaGlmdF9jb2xvchgKIAEoCVITcmVxdWVzdGVyU2hpZn'
    'RDb2xvchIqChF0YXJnZXRfc2hpZnRfbmFtZRgLIAEoCVIPdGFyZ2V0U2hpZnROYW1lEiwKEnRh'
    'cmdldF9zaGlmdF9jb2xvchgMIAEoCVIQdGFyZ2V0U2hpZnRDb2xvchIWCgZyZWFzb24YDSABKA'
    'lSBnJlYXNvbhIWCgZzdGF0dXMYDiABKAlSBnN0YXR1cxIfCgtyZXZpZXdfbm90ZRgPIAEoCVIK'
    'cmV2aWV3Tm90ZRIdCgpjcmVhdGVkX2F0GBAgASgJUgljcmVhdGVkQXQ=');

@$core.Deprecated('Use listShiftSwapRequestsRequestDescriptor instead')
const ListShiftSwapRequestsRequest$json = {
  '1': 'ListShiftSwapRequestsRequest',
};

/// Descriptor for `ListShiftSwapRequestsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listShiftSwapRequestsRequestDescriptor =
    $convert.base64Decode('ChxMaXN0U2hpZnRTd2FwUmVxdWVzdHNSZXF1ZXN0');

@$core.Deprecated('Use listShiftSwapRequestsResponseDescriptor instead')
const ListShiftSwapRequestsResponse$json = {
  '1': 'ListShiftSwapRequestsResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ShiftSwapRequestItem',
      '10': 'items'
    },
  ],
};

/// Descriptor for `ListShiftSwapRequestsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listShiftSwapRequestsResponseDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0U2hpZnRTd2FwUmVxdWVzdHNSZXNwb25zZRIyCgVpdGVtcxgBIAMoCzIcLnBvcy52MS'
        '5TaGlmdFN3YXBSZXF1ZXN0SXRlbVIFaXRlbXM=');

@$core.Deprecated('Use createShiftSwapRequestRequestDescriptor instead')
const CreateShiftSwapRequestRequest$json = {
  '1': 'CreateShiftSwapRequestRequest',
  '2': [
    {'1': 'target_id', '3': 1, '4': 1, '5': 9, '10': 'targetId'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `CreateShiftSwapRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createShiftSwapRequestRequestDescriptor =
    $convert.base64Decode(
        'Ch1DcmVhdGVTaGlmdFN3YXBSZXF1ZXN0UmVxdWVzdBIbCgl0YXJnZXRfaWQYASABKAlSCHRhcm'
        'dldElkEhIKBGRhdGUYAiABKAlSBGRhdGUSFgoGcmVhc29uGAMgASgJUgZyZWFzb24=');

@$core.Deprecated('Use createShiftSwapRequestResponseDescriptor instead')
const CreateShiftSwapRequestResponse$json = {
  '1': 'CreateShiftSwapRequestResponse',
  '2': [
    {
      '1': 'item',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ShiftSwapRequestItem',
      '10': 'item'
    },
  ],
};

/// Descriptor for `CreateShiftSwapRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createShiftSwapRequestResponseDescriptor =
    $convert.base64Decode(
        'Ch5DcmVhdGVTaGlmdFN3YXBSZXF1ZXN0UmVzcG9uc2USMAoEaXRlbRgBIAEoCzIcLnBvcy52MS'
        '5TaGlmdFN3YXBSZXF1ZXN0SXRlbVIEaXRlbQ==');

@$core.Deprecated('Use shiftSwapActionRequestDescriptor instead')
const ShiftSwapActionRequest$json = {
  '1': 'ShiftSwapActionRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'note', '3': 2, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `ShiftSwapActionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shiftSwapActionRequestDescriptor =
    $convert.base64Decode(
        'ChZTaGlmdFN3YXBBY3Rpb25SZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBISCgRub3RlGAIgASgJUg'
        'Rub3Rl');

@$core.Deprecated('Use shiftSwapActionResponseDescriptor instead')
const ShiftSwapActionResponse$json = {
  '1': 'ShiftSwapActionResponse',
  '2': [
    {
      '1': 'item',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ShiftSwapRequestItem',
      '10': 'item'
    },
  ],
};

/// Descriptor for `ShiftSwapActionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shiftSwapActionResponseDescriptor =
    $convert.base64Decode(
        'ChdTaGlmdFN3YXBBY3Rpb25SZXNwb25zZRIwCgRpdGVtGAEgASgLMhwucG9zLnYxLlNoaWZ0U3'
        'dhcFJlcXVlc3RJdGVtUgRpdGVt');

@$core.Deprecated('Use directSwapShiftsRequestDescriptor instead')
const DirectSwapShiftsRequest$json = {
  '1': 'DirectSwapShiftsRequest',
  '2': [
    {'1': 'requester_id', '3': 1, '4': 1, '5': 9, '10': 'requesterId'},
    {'1': 'target_id', '3': 2, '4': 1, '5': 9, '10': 'targetId'},
    {'1': 'date', '3': 3, '4': 1, '5': 9, '10': 'date'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `DirectSwapShiftsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List directSwapShiftsRequestDescriptor = $convert.base64Decode(
    'ChdEaXJlY3RTd2FwU2hpZnRzUmVxdWVzdBIhCgxyZXF1ZXN0ZXJfaWQYASABKAlSC3JlcXVlc3'
    'RlcklkEhsKCXRhcmdldF9pZBgCIAEoCVIIdGFyZ2V0SWQSEgoEZGF0ZRgDIAEoCVIEZGF0ZRIW'
    'CgZyZWFzb24YBCABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use directSwapShiftsResponseDescriptor instead')
const DirectSwapShiftsResponse$json = {
  '1': 'DirectSwapShiftsResponse',
  '2': [
    {
      '1': 'schedules',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.WorkScheduleEntry',
      '10': 'schedules'
    },
  ],
};

/// Descriptor for `DirectSwapShiftsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List directSwapShiftsResponseDescriptor =
    $convert.base64Decode(
        'ChhEaXJlY3RTd2FwU2hpZnRzUmVzcG9uc2USNwoJc2NoZWR1bGVzGAEgAygLMhkucG9zLnYxLl'
        'dvcmtTY2hlZHVsZUVudHJ5UglzY2hlZHVsZXM=');

const $core.Map<$core.String, $core.dynamic> WorkScheduleServiceBase$json = {
  '1': 'WorkScheduleService',
  '2': [
    {
      '1': 'GetWorkScheduleSettings',
      '2': '.pos.v1.GetWorkScheduleSettingsRequest',
      '3': '.pos.v1.GetWorkScheduleSettingsResponse'
    },
    {
      '1': 'UpdateWorkScheduleSettings',
      '2': '.pos.v1.UpdateWorkScheduleSettingsRequest',
      '3': '.pos.v1.UpdateWorkScheduleSettingsResponse'
    },
    {
      '1': 'ListWorkShiftTemplates',
      '2': '.pos.v1.ListWorkShiftTemplatesRequest',
      '3': '.pos.v1.ListWorkShiftTemplatesResponse'
    },
    {
      '1': 'CreateWorkShiftTemplate',
      '2': '.pos.v1.CreateWorkShiftTemplateRequest',
      '3': '.pos.v1.CreateWorkShiftTemplateResponse'
    },
    {
      '1': 'UpdateWorkShiftTemplate',
      '2': '.pos.v1.UpdateWorkShiftTemplateRequest',
      '3': '.pos.v1.UpdateWorkShiftTemplateResponse'
    },
    {
      '1': 'ListWorkSchedules',
      '2': '.pos.v1.ListWorkSchedulesRequest',
      '3': '.pos.v1.ListWorkSchedulesResponse'
    },
    {
      '1': 'UpsertWorkSchedules',
      '2': '.pos.v1.UpsertWorkSchedulesRequest',
      '3': '.pos.v1.UpsertWorkSchedulesResponse'
    },
    {
      '1': 'CopyLastWeekSchedules',
      '2': '.pos.v1.CopyLastWeekSchedulesRequest',
      '3': '.pos.v1.CopyLastWeekSchedulesResponse'
    },
    {
      '1': 'ListWorkHolidays',
      '2': '.pos.v1.ListWorkHolidaysRequest',
      '3': '.pos.v1.ListWorkHolidaysResponse'
    },
    {
      '1': 'CreateWorkHoliday',
      '2': '.pos.v1.CreateWorkHolidayRequest',
      '3': '.pos.v1.CreateWorkHolidayResponse'
    },
    {
      '1': 'UpdateWorkHoliday',
      '2': '.pos.v1.UpdateWorkHolidayRequest',
      '3': '.pos.v1.UpdateWorkHolidayResponse'
    },
    {
      '1': 'DeleteWorkHoliday',
      '2': '.pos.v1.DeleteWorkHolidayRequest',
      '3': '.pos.v1.DeleteWorkHolidayResponse'
    },
    {
      '1': 'ListLeaveRequests',
      '2': '.pos.v1.ListLeaveRequestsRequest',
      '3': '.pos.v1.ListLeaveRequestsResponse'
    },
    {
      '1': 'CreateLeaveRequest',
      '2': '.pos.v1.CreateLeaveRequestRequest',
      '3': '.pos.v1.CreateLeaveRequestResponse'
    },
    {
      '1': 'CancelLeaveRequest',
      '2': '.pos.v1.CancelLeaveRequestRequest',
      '3': '.pos.v1.CancelLeaveRequestResponse'
    },
    {
      '1': 'ApproveLeaveRequest',
      '2': '.pos.v1.ReviewLeaveRequestRequest',
      '3': '.pos.v1.ReviewLeaveRequestResponse'
    },
    {
      '1': 'RejectLeaveRequest',
      '2': '.pos.v1.ReviewLeaveRequestRequest',
      '3': '.pos.v1.ReviewLeaveRequestResponse'
    },
    {
      '1': 'GetLeaveSummary',
      '2': '.pos.v1.GetLeaveSummaryRequest',
      '3': '.pos.v1.GetLeaveSummaryResponse'
    },
    {
      '1': 'ListShiftSwapRequests',
      '2': '.pos.v1.ListShiftSwapRequestsRequest',
      '3': '.pos.v1.ListShiftSwapRequestsResponse'
    },
    {
      '1': 'CreateShiftSwapRequest',
      '2': '.pos.v1.CreateShiftSwapRequestRequest',
      '3': '.pos.v1.CreateShiftSwapRequestResponse'
    },
    {
      '1': 'AcceptShiftSwapRequest',
      '2': '.pos.v1.ShiftSwapActionRequest',
      '3': '.pos.v1.ShiftSwapActionResponse'
    },
    {
      '1': 'DeclineShiftSwapRequest',
      '2': '.pos.v1.ShiftSwapActionRequest',
      '3': '.pos.v1.ShiftSwapActionResponse'
    },
    {
      '1': 'ApproveShiftSwapRequest',
      '2': '.pos.v1.ShiftSwapActionRequest',
      '3': '.pos.v1.ShiftSwapActionResponse'
    },
    {
      '1': 'RejectShiftSwapRequest',
      '2': '.pos.v1.ShiftSwapActionRequest',
      '3': '.pos.v1.ShiftSwapActionResponse'
    },
    {
      '1': 'CancelShiftSwapRequest',
      '2': '.pos.v1.ShiftSwapActionRequest',
      '3': '.pos.v1.ShiftSwapActionResponse'
    },
    {
      '1': 'DirectSwapShifts',
      '2': '.pos.v1.DirectSwapShiftsRequest',
      '3': '.pos.v1.DirectSwapShiftsResponse'
    },
  ],
};

@$core.Deprecated('Use workScheduleServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    WorkScheduleServiceBase$messageJson = {
  '.pos.v1.GetWorkScheduleSettingsRequest': GetWorkScheduleSettingsRequest$json,
  '.pos.v1.GetWorkScheduleSettingsResponse':
      GetWorkScheduleSettingsResponse$json,
  '.pos.v1.WorkScheduleSettings': WorkScheduleSettings$json,
  '.pos.v1.UpdateWorkScheduleSettingsRequest':
      UpdateWorkScheduleSettingsRequest$json,
  '.pos.v1.UpdateWorkScheduleSettingsResponse':
      UpdateWorkScheduleSettingsResponse$json,
  '.pos.v1.ListWorkShiftTemplatesRequest': ListWorkShiftTemplatesRequest$json,
  '.pos.v1.ListWorkShiftTemplatesResponse': ListWorkShiftTemplatesResponse$json,
  '.pos.v1.WorkShiftTemplate': WorkShiftTemplate$json,
  '.pos.v1.CreateWorkShiftTemplateRequest': CreateWorkShiftTemplateRequest$json,
  '.pos.v1.CreateWorkShiftTemplateResponse':
      CreateWorkShiftTemplateResponse$json,
  '.pos.v1.UpdateWorkShiftTemplateRequest': UpdateWorkShiftTemplateRequest$json,
  '.pos.v1.UpdateWorkShiftTemplateResponse':
      UpdateWorkShiftTemplateResponse$json,
  '.pos.v1.ListWorkSchedulesRequest': ListWorkSchedulesRequest$json,
  '.pos.v1.ListWorkSchedulesResponse': ListWorkSchedulesResponse$json,
  '.pos.v1.WorkEmployeeItem': WorkEmployeeItem$json,
  '.pos.v1.WorkScheduleEntry': WorkScheduleEntry$json,
  '.pos.v1.WorkHoliday': WorkHoliday$json,
  '.pos.v1.UpsertWorkSchedulesRequest': UpsertWorkSchedulesRequest$json,
  '.pos.v1.WorkScheduleMutation': WorkScheduleMutation$json,
  '.pos.v1.UpsertWorkSchedulesResponse': UpsertWorkSchedulesResponse$json,
  '.pos.v1.CopyLastWeekSchedulesRequest': CopyLastWeekSchedulesRequest$json,
  '.pos.v1.CopyLastWeekSchedulesResponse': CopyLastWeekSchedulesResponse$json,
  '.pos.v1.ListWorkHolidaysRequest': ListWorkHolidaysRequest$json,
  '.pos.v1.ListWorkHolidaysResponse': ListWorkHolidaysResponse$json,
  '.pos.v1.CreateWorkHolidayRequest': CreateWorkHolidayRequest$json,
  '.pos.v1.CreateWorkHolidayResponse': CreateWorkHolidayResponse$json,
  '.pos.v1.UpdateWorkHolidayRequest': UpdateWorkHolidayRequest$json,
  '.pos.v1.UpdateWorkHolidayResponse': UpdateWorkHolidayResponse$json,
  '.pos.v1.DeleteWorkHolidayRequest': DeleteWorkHolidayRequest$json,
  '.pos.v1.DeleteWorkHolidayResponse': DeleteWorkHolidayResponse$json,
  '.pos.v1.ListLeaveRequestsRequest': ListLeaveRequestsRequest$json,
  '.pos.v1.ListLeaveRequestsResponse': ListLeaveRequestsResponse$json,
  '.pos.v1.LeaveRequestItem': LeaveRequestItem$json,
  '.pos.v1.CreateLeaveRequestRequest': CreateLeaveRequestRequest$json,
  '.pos.v1.CreateLeaveRequestResponse': CreateLeaveRequestResponse$json,
  '.pos.v1.CancelLeaveRequestRequest': CancelLeaveRequestRequest$json,
  '.pos.v1.CancelLeaveRequestResponse': CancelLeaveRequestResponse$json,
  '.pos.v1.ReviewLeaveRequestRequest': ReviewLeaveRequestRequest$json,
  '.pos.v1.ReviewLeaveRequestResponse': ReviewLeaveRequestResponse$json,
  '.pos.v1.GetLeaveSummaryRequest': GetLeaveSummaryRequest$json,
  '.pos.v1.GetLeaveSummaryResponse': GetLeaveSummaryResponse$json,
  '.pos.v1.LeaveSummaryRow': LeaveSummaryRow$json,
  '.pos.v1.ListShiftSwapRequestsRequest': ListShiftSwapRequestsRequest$json,
  '.pos.v1.ListShiftSwapRequestsResponse': ListShiftSwapRequestsResponse$json,
  '.pos.v1.ShiftSwapRequestItem': ShiftSwapRequestItem$json,
  '.pos.v1.CreateShiftSwapRequestRequest': CreateShiftSwapRequestRequest$json,
  '.pos.v1.CreateShiftSwapRequestResponse': CreateShiftSwapRequestResponse$json,
  '.pos.v1.ShiftSwapActionRequest': ShiftSwapActionRequest$json,
  '.pos.v1.ShiftSwapActionResponse': ShiftSwapActionResponse$json,
  '.pos.v1.DirectSwapShiftsRequest': DirectSwapShiftsRequest$json,
  '.pos.v1.DirectSwapShiftsResponse': DirectSwapShiftsResponse$json,
};

/// Descriptor for `WorkScheduleService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List workScheduleServiceDescriptor = $convert.base64Decode(
    'ChNXb3JrU2NoZWR1bGVTZXJ2aWNlEmoKF0dldFdvcmtTY2hlZHVsZVNldHRpbmdzEiYucG9zLn'
    'YxLkdldFdvcmtTY2hlZHVsZVNldHRpbmdzUmVxdWVzdBonLnBvcy52MS5HZXRXb3JrU2NoZWR1'
    'bGVTZXR0aW5nc1Jlc3BvbnNlEnMKGlVwZGF0ZVdvcmtTY2hlZHVsZVNldHRpbmdzEikucG9zLn'
    'YxLlVwZGF0ZVdvcmtTY2hlZHVsZVNldHRpbmdzUmVxdWVzdBoqLnBvcy52MS5VcGRhdGVXb3Jr'
    'U2NoZWR1bGVTZXR0aW5nc1Jlc3BvbnNlEmcKFkxpc3RXb3JrU2hpZnRUZW1wbGF0ZXMSJS5wb3'
    'MudjEuTGlzdFdvcmtTaGlmdFRlbXBsYXRlc1JlcXVlc3QaJi5wb3MudjEuTGlzdFdvcmtTaGlm'
    'dFRlbXBsYXRlc1Jlc3BvbnNlEmoKF0NyZWF0ZVdvcmtTaGlmdFRlbXBsYXRlEiYucG9zLnYxLk'
    'NyZWF0ZVdvcmtTaGlmdFRlbXBsYXRlUmVxdWVzdBonLnBvcy52MS5DcmVhdGVXb3JrU2hpZnRU'
    'ZW1wbGF0ZVJlc3BvbnNlEmoKF1VwZGF0ZVdvcmtTaGlmdFRlbXBsYXRlEiYucG9zLnYxLlVwZG'
    'F0ZVdvcmtTaGlmdFRlbXBsYXRlUmVxdWVzdBonLnBvcy52MS5VcGRhdGVXb3JrU2hpZnRUZW1w'
    'bGF0ZVJlc3BvbnNlElgKEUxpc3RXb3JrU2NoZWR1bGVzEiAucG9zLnYxLkxpc3RXb3JrU2NoZW'
    'R1bGVzUmVxdWVzdBohLnBvcy52MS5MaXN0V29ya1NjaGVkdWxlc1Jlc3BvbnNlEl4KE1Vwc2Vy'
    'dFdvcmtTY2hlZHVsZXMSIi5wb3MudjEuVXBzZXJ0V29ya1NjaGVkdWxlc1JlcXVlc3QaIy5wb3'
    'MudjEuVXBzZXJ0V29ya1NjaGVkdWxlc1Jlc3BvbnNlEmQKFUNvcHlMYXN0V2Vla1NjaGVkdWxl'
    'cxIkLnBvcy52MS5Db3B5TGFzdFdlZWtTY2hlZHVsZXNSZXF1ZXN0GiUucG9zLnYxLkNvcHlMYX'
    'N0V2Vla1NjaGVkdWxlc1Jlc3BvbnNlElUKEExpc3RXb3JrSG9saWRheXMSHy5wb3MudjEuTGlz'
    'dFdvcmtIb2xpZGF5c1JlcXVlc3QaIC5wb3MudjEuTGlzdFdvcmtIb2xpZGF5c1Jlc3BvbnNlEl'
    'gKEUNyZWF0ZVdvcmtIb2xpZGF5EiAucG9zLnYxLkNyZWF0ZVdvcmtIb2xpZGF5UmVxdWVzdBoh'
    'LnBvcy52MS5DcmVhdGVXb3JrSG9saWRheVJlc3BvbnNlElgKEVVwZGF0ZVdvcmtIb2xpZGF5Ei'
    'AucG9zLnYxLlVwZGF0ZVdvcmtIb2xpZGF5UmVxdWVzdBohLnBvcy52MS5VcGRhdGVXb3JrSG9s'
    'aWRheVJlc3BvbnNlElgKEURlbGV0ZVdvcmtIb2xpZGF5EiAucG9zLnYxLkRlbGV0ZVdvcmtIb2'
    'xpZGF5UmVxdWVzdBohLnBvcy52MS5EZWxldGVXb3JrSG9saWRheVJlc3BvbnNlElgKEUxpc3RM'
    'ZWF2ZVJlcXVlc3RzEiAucG9zLnYxLkxpc3RMZWF2ZVJlcXVlc3RzUmVxdWVzdBohLnBvcy52MS'
    '5MaXN0TGVhdmVSZXF1ZXN0c1Jlc3BvbnNlElsKEkNyZWF0ZUxlYXZlUmVxdWVzdBIhLnBvcy52'
    'MS5DcmVhdGVMZWF2ZVJlcXVlc3RSZXF1ZXN0GiIucG9zLnYxLkNyZWF0ZUxlYXZlUmVxdWVzdF'
    'Jlc3BvbnNlElsKEkNhbmNlbExlYXZlUmVxdWVzdBIhLnBvcy52MS5DYW5jZWxMZWF2ZVJlcXVl'
    'c3RSZXF1ZXN0GiIucG9zLnYxLkNhbmNlbExlYXZlUmVxdWVzdFJlc3BvbnNlElwKE0FwcHJvdm'
    'VMZWF2ZVJlcXVlc3QSIS5wb3MudjEuUmV2aWV3TGVhdmVSZXF1ZXN0UmVxdWVzdBoiLnBvcy52'
    'MS5SZXZpZXdMZWF2ZVJlcXVlc3RSZXNwb25zZRJbChJSZWplY3RMZWF2ZVJlcXVlc3QSIS5wb3'
    'MudjEuUmV2aWV3TGVhdmVSZXF1ZXN0UmVxdWVzdBoiLnBvcy52MS5SZXZpZXdMZWF2ZVJlcXVl'
    'c3RSZXNwb25zZRJSCg9HZXRMZWF2ZVN1bW1hcnkSHi5wb3MudjEuR2V0TGVhdmVTdW1tYXJ5Um'
    'VxdWVzdBofLnBvcy52MS5HZXRMZWF2ZVN1bW1hcnlSZXNwb25zZRJkChVMaXN0U2hpZnRTd2Fw'
    'UmVxdWVzdHMSJC5wb3MudjEuTGlzdFNoaWZ0U3dhcFJlcXVlc3RzUmVxdWVzdBolLnBvcy52MS'
    '5MaXN0U2hpZnRTd2FwUmVxdWVzdHNSZXNwb25zZRJnChZDcmVhdGVTaGlmdFN3YXBSZXF1ZXN0'
    'EiUucG9zLnYxLkNyZWF0ZVNoaWZ0U3dhcFJlcXVlc3RSZXF1ZXN0GiYucG9zLnYxLkNyZWF0ZV'
    'NoaWZ0U3dhcFJlcXVlc3RSZXNwb25zZRJZChZBY2NlcHRTaGlmdFN3YXBSZXF1ZXN0Eh4ucG9z'
    'LnYxLlNoaWZ0U3dhcEFjdGlvblJlcXVlc3QaHy5wb3MudjEuU2hpZnRTd2FwQWN0aW9uUmVzcG'
    '9uc2USWgoXRGVjbGluZVNoaWZ0U3dhcFJlcXVlc3QSHi5wb3MudjEuU2hpZnRTd2FwQWN0aW9u'
    'UmVxdWVzdBofLnBvcy52MS5TaGlmdFN3YXBBY3Rpb25SZXNwb25zZRJaChdBcHByb3ZlU2hpZn'
    'RTd2FwUmVxdWVzdBIeLnBvcy52MS5TaGlmdFN3YXBBY3Rpb25SZXF1ZXN0Gh8ucG9zLnYxLlNo'
    'aWZ0U3dhcEFjdGlvblJlc3BvbnNlElkKFlJlamVjdFNoaWZ0U3dhcFJlcXVlc3QSHi5wb3Mudj'
    'EuU2hpZnRTd2FwQWN0aW9uUmVxdWVzdBofLnBvcy52MS5TaGlmdFN3YXBBY3Rpb25SZXNwb25z'
    'ZRJZChZDYW5jZWxTaGlmdFN3YXBSZXF1ZXN0Eh4ucG9zLnYxLlNoaWZ0U3dhcEFjdGlvblJlcX'
    'Vlc3QaHy5wb3MudjEuU2hpZnRTd2FwQWN0aW9uUmVzcG9uc2USVQoQRGlyZWN0U3dhcFNoaWZ0'
    'cxIfLnBvcy52MS5EaXJlY3RTd2FwU2hpZnRzUmVxdWVzdBogLnBvcy52MS5EaXJlY3RTd2FwU2'
    'hpZnRzUmVzcG9uc2U=');
