// This is a generated file - do not edit.
//
// Generated from pos/v1/work_schedule.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'work_schedule.pb.dart' as $0;
import 'work_schedule.pbjson.dart';

export 'work_schedule.pb.dart';

abstract class WorkScheduleServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetWorkScheduleSettingsResponse> getWorkScheduleSettings(
      $pb.ServerContext ctx, $0.GetWorkScheduleSettingsRequest request);
  $async.Future<$0.UpdateWorkScheduleSettingsResponse>
      updateWorkScheduleSettings(
          $pb.ServerContext ctx, $0.UpdateWorkScheduleSettingsRequest request);
  $async.Future<$0.ListWorkShiftTemplatesResponse> listWorkShiftTemplates(
      $pb.ServerContext ctx, $0.ListWorkShiftTemplatesRequest request);
  $async.Future<$0.CreateWorkShiftTemplateResponse> createWorkShiftTemplate(
      $pb.ServerContext ctx, $0.CreateWorkShiftTemplateRequest request);
  $async.Future<$0.UpdateWorkShiftTemplateResponse> updateWorkShiftTemplate(
      $pb.ServerContext ctx, $0.UpdateWorkShiftTemplateRequest request);
  $async.Future<$0.ListWorkSchedulesResponse> listWorkSchedules(
      $pb.ServerContext ctx, $0.ListWorkSchedulesRequest request);
  $async.Future<$0.UpsertWorkSchedulesResponse> upsertWorkSchedules(
      $pb.ServerContext ctx, $0.UpsertWorkSchedulesRequest request);
  $async.Future<$0.CopyLastWeekSchedulesResponse> copyLastWeekSchedules(
      $pb.ServerContext ctx, $0.CopyLastWeekSchedulesRequest request);
  $async.Future<$0.ListWorkHolidaysResponse> listWorkHolidays(
      $pb.ServerContext ctx, $0.ListWorkHolidaysRequest request);
  $async.Future<$0.CreateWorkHolidayResponse> createWorkHoliday(
      $pb.ServerContext ctx, $0.CreateWorkHolidayRequest request);
  $async.Future<$0.UpdateWorkHolidayResponse> updateWorkHoliday(
      $pb.ServerContext ctx, $0.UpdateWorkHolidayRequest request);
  $async.Future<$0.DeleteWorkHolidayResponse> deleteWorkHoliday(
      $pb.ServerContext ctx, $0.DeleteWorkHolidayRequest request);
  $async.Future<$0.ListLeaveRequestsResponse> listLeaveRequests(
      $pb.ServerContext ctx, $0.ListLeaveRequestsRequest request);
  $async.Future<$0.CreateLeaveRequestResponse> createLeaveRequest(
      $pb.ServerContext ctx, $0.CreateLeaveRequestRequest request);
  $async.Future<$0.CancelLeaveRequestResponse> cancelLeaveRequest(
      $pb.ServerContext ctx, $0.CancelLeaveRequestRequest request);
  $async.Future<$0.ReviewLeaveRequestResponse> approveLeaveRequest(
      $pb.ServerContext ctx, $0.ReviewLeaveRequestRequest request);
  $async.Future<$0.ReviewLeaveRequestResponse> rejectLeaveRequest(
      $pb.ServerContext ctx, $0.ReviewLeaveRequestRequest request);
  $async.Future<$0.GetLeaveSummaryResponse> getLeaveSummary(
      $pb.ServerContext ctx, $0.GetLeaveSummaryRequest request);
  $async.Future<$0.ListShiftSwapRequestsResponse> listShiftSwapRequests(
      $pb.ServerContext ctx, $0.ListShiftSwapRequestsRequest request);
  $async.Future<$0.CreateShiftSwapRequestResponse> createShiftSwapRequest(
      $pb.ServerContext ctx, $0.CreateShiftSwapRequestRequest request);
  $async.Future<$0.ShiftSwapActionResponse> acceptShiftSwapRequest(
      $pb.ServerContext ctx, $0.ShiftSwapActionRequest request);
  $async.Future<$0.ShiftSwapActionResponse> declineShiftSwapRequest(
      $pb.ServerContext ctx, $0.ShiftSwapActionRequest request);
  $async.Future<$0.ShiftSwapActionResponse> approveShiftSwapRequest(
      $pb.ServerContext ctx, $0.ShiftSwapActionRequest request);
  $async.Future<$0.ShiftSwapActionResponse> rejectShiftSwapRequest(
      $pb.ServerContext ctx, $0.ShiftSwapActionRequest request);
  $async.Future<$0.ShiftSwapActionResponse> cancelShiftSwapRequest(
      $pb.ServerContext ctx, $0.ShiftSwapActionRequest request);
  $async.Future<$0.DirectSwapShiftsResponse> directSwapShifts(
      $pb.ServerContext ctx, $0.DirectSwapShiftsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetWorkScheduleSettings':
        return $0.GetWorkScheduleSettingsRequest();
      case 'UpdateWorkScheduleSettings':
        return $0.UpdateWorkScheduleSettingsRequest();
      case 'ListWorkShiftTemplates':
        return $0.ListWorkShiftTemplatesRequest();
      case 'CreateWorkShiftTemplate':
        return $0.CreateWorkShiftTemplateRequest();
      case 'UpdateWorkShiftTemplate':
        return $0.UpdateWorkShiftTemplateRequest();
      case 'ListWorkSchedules':
        return $0.ListWorkSchedulesRequest();
      case 'UpsertWorkSchedules':
        return $0.UpsertWorkSchedulesRequest();
      case 'CopyLastWeekSchedules':
        return $0.CopyLastWeekSchedulesRequest();
      case 'ListWorkHolidays':
        return $0.ListWorkHolidaysRequest();
      case 'CreateWorkHoliday':
        return $0.CreateWorkHolidayRequest();
      case 'UpdateWorkHoliday':
        return $0.UpdateWorkHolidayRequest();
      case 'DeleteWorkHoliday':
        return $0.DeleteWorkHolidayRequest();
      case 'ListLeaveRequests':
        return $0.ListLeaveRequestsRequest();
      case 'CreateLeaveRequest':
        return $0.CreateLeaveRequestRequest();
      case 'CancelLeaveRequest':
        return $0.CancelLeaveRequestRequest();
      case 'ApproveLeaveRequest':
        return $0.ReviewLeaveRequestRequest();
      case 'RejectLeaveRequest':
        return $0.ReviewLeaveRequestRequest();
      case 'GetLeaveSummary':
        return $0.GetLeaveSummaryRequest();
      case 'ListShiftSwapRequests':
        return $0.ListShiftSwapRequestsRequest();
      case 'CreateShiftSwapRequest':
        return $0.CreateShiftSwapRequestRequest();
      case 'AcceptShiftSwapRequest':
        return $0.ShiftSwapActionRequest();
      case 'DeclineShiftSwapRequest':
        return $0.ShiftSwapActionRequest();
      case 'ApproveShiftSwapRequest':
        return $0.ShiftSwapActionRequest();
      case 'RejectShiftSwapRequest':
        return $0.ShiftSwapActionRequest();
      case 'CancelShiftSwapRequest':
        return $0.ShiftSwapActionRequest();
      case 'DirectSwapShifts':
        return $0.DirectSwapShiftsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetWorkScheduleSettings':
        return getWorkScheduleSettings(
            ctx, request as $0.GetWorkScheduleSettingsRequest);
      case 'UpdateWorkScheduleSettings':
        return updateWorkScheduleSettings(
            ctx, request as $0.UpdateWorkScheduleSettingsRequest);
      case 'ListWorkShiftTemplates':
        return listWorkShiftTemplates(
            ctx, request as $0.ListWorkShiftTemplatesRequest);
      case 'CreateWorkShiftTemplate':
        return createWorkShiftTemplate(
            ctx, request as $0.CreateWorkShiftTemplateRequest);
      case 'UpdateWorkShiftTemplate':
        return updateWorkShiftTemplate(
            ctx, request as $0.UpdateWorkShiftTemplateRequest);
      case 'ListWorkSchedules':
        return listWorkSchedules(ctx, request as $0.ListWorkSchedulesRequest);
      case 'UpsertWorkSchedules':
        return upsertWorkSchedules(
            ctx, request as $0.UpsertWorkSchedulesRequest);
      case 'CopyLastWeekSchedules':
        return copyLastWeekSchedules(
            ctx, request as $0.CopyLastWeekSchedulesRequest);
      case 'ListWorkHolidays':
        return listWorkHolidays(ctx, request as $0.ListWorkHolidaysRequest);
      case 'CreateWorkHoliday':
        return createWorkHoliday(ctx, request as $0.CreateWorkHolidayRequest);
      case 'UpdateWorkHoliday':
        return updateWorkHoliday(ctx, request as $0.UpdateWorkHolidayRequest);
      case 'DeleteWorkHoliday':
        return deleteWorkHoliday(ctx, request as $0.DeleteWorkHolidayRequest);
      case 'ListLeaveRequests':
        return listLeaveRequests(ctx, request as $0.ListLeaveRequestsRequest);
      case 'CreateLeaveRequest':
        return createLeaveRequest(ctx, request as $0.CreateLeaveRequestRequest);
      case 'CancelLeaveRequest':
        return cancelLeaveRequest(ctx, request as $0.CancelLeaveRequestRequest);
      case 'ApproveLeaveRequest':
        return approveLeaveRequest(
            ctx, request as $0.ReviewLeaveRequestRequest);
      case 'RejectLeaveRequest':
        return rejectLeaveRequest(ctx, request as $0.ReviewLeaveRequestRequest);
      case 'GetLeaveSummary':
        return getLeaveSummary(ctx, request as $0.GetLeaveSummaryRequest);
      case 'ListShiftSwapRequests':
        return listShiftSwapRequests(
            ctx, request as $0.ListShiftSwapRequestsRequest);
      case 'CreateShiftSwapRequest':
        return createShiftSwapRequest(
            ctx, request as $0.CreateShiftSwapRequestRequest);
      case 'AcceptShiftSwapRequest':
        return acceptShiftSwapRequest(
            ctx, request as $0.ShiftSwapActionRequest);
      case 'DeclineShiftSwapRequest':
        return declineShiftSwapRequest(
            ctx, request as $0.ShiftSwapActionRequest);
      case 'ApproveShiftSwapRequest':
        return approveShiftSwapRequest(
            ctx, request as $0.ShiftSwapActionRequest);
      case 'RejectShiftSwapRequest':
        return rejectShiftSwapRequest(
            ctx, request as $0.ShiftSwapActionRequest);
      case 'CancelShiftSwapRequest':
        return cancelShiftSwapRequest(
            ctx, request as $0.ShiftSwapActionRequest);
      case 'DirectSwapShifts':
        return directSwapShifts(ctx, request as $0.DirectSwapShiftsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      WorkScheduleServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => WorkScheduleServiceBase$messageJson;
}
