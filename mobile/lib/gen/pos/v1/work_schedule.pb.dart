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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class WorkScheduleSettings extends $pb.GeneratedMessage {
  factory WorkScheduleSettings({
    $core.bool? scheduleEnabled,
    $core.bool? holidayEnabled,
    $core.bool? swapEnabled,
    $core.bool? leaveEnabled,
  }) {
    final result = WorkScheduleSettings._();
    if (scheduleEnabled != null) result.scheduleEnabled = scheduleEnabled;
    if (holidayEnabled != null) result.holidayEnabled = holidayEnabled;
    if (swapEnabled != null) result.swapEnabled = swapEnabled;
    if (leaveEnabled != null) result.leaveEnabled = leaveEnabled;
    return result;
  }

  WorkScheduleSettings._();

  factory WorkScheduleSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkScheduleSettings()..mergeFromBuffer(data, registry);
  factory WorkScheduleSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkScheduleSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WorkScheduleSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: WorkScheduleSettings.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'scheduleEnabled')
    ..aOB(2, _omitFieldNames ? '' : 'holidayEnabled')
    ..aOB(3, _omitFieldNames ? '' : 'swapEnabled')
    ..aOB(4, _omitFieldNames ? '' : 'leaveEnabled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkScheduleSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkScheduleSettings copyWith(void Function(WorkScheduleSettings) updates) =>
      super.copyWith((message) => updates(message as WorkScheduleSettings))
          as WorkScheduleSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use WorkScheduleSettings() / WorkScheduleSettings.new instead')
  static WorkScheduleSettings create() => WorkScheduleSettings._();
  static $pb.GeneratedMessage $_createMessage() => WorkScheduleSettings._();
  @$core.override
  WorkScheduleSettings createEmptyInstance() => WorkScheduleSettings._();
  @$core.pragma('dart2js:noInline')
  static WorkScheduleSettings getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WorkScheduleSettings>(
          WorkScheduleSettings.$_createMessage);
  static WorkScheduleSettings? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get scheduleEnabled => $_getBF(0);
  @$pb.TagNumber(1)
  set scheduleEnabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScheduleEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearScheduleEnabled() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get holidayEnabled => $_getBF(1);
  @$pb.TagNumber(2)
  set holidayEnabled($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHolidayEnabled() => $_has(1);
  @$pb.TagNumber(2)
  void clearHolidayEnabled() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get swapEnabled => $_getBF(2);
  @$pb.TagNumber(3)
  set swapEnabled($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSwapEnabled() => $_has(2);
  @$pb.TagNumber(3)
  void clearSwapEnabled() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get leaveEnabled => $_getBF(3);
  @$pb.TagNumber(4)
  set leaveEnabled($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLeaveEnabled() => $_has(3);
  @$pb.TagNumber(4)
  void clearLeaveEnabled() => $_clearField(4);
}

class GetWorkScheduleSettingsRequest extends $pb.GeneratedMessage {
  factory GetWorkScheduleSettingsRequest() =>
      GetWorkScheduleSettingsRequest._();

  GetWorkScheduleSettingsRequest._();

  factory GetWorkScheduleSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWorkScheduleSettingsRequest()..mergeFromBuffer(data, registry);
  factory GetWorkScheduleSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWorkScheduleSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetWorkScheduleSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetWorkScheduleSettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWorkScheduleSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWorkScheduleSettingsRequest copyWith(
          void Function(GetWorkScheduleSettingsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetWorkScheduleSettingsRequest))
          as GetWorkScheduleSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetWorkScheduleSettingsRequest() / GetWorkScheduleSettingsRequest.new instead')
  static GetWorkScheduleSettingsRequest create() =>
      GetWorkScheduleSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetWorkScheduleSettingsRequest._();
  @$core.override
  GetWorkScheduleSettingsRequest createEmptyInstance() =>
      GetWorkScheduleSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetWorkScheduleSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetWorkScheduleSettingsRequest>(
          GetWorkScheduleSettingsRequest.$_createMessage);
  static GetWorkScheduleSettingsRequest? _defaultInstance;
}

class GetWorkScheduleSettingsResponse extends $pb.GeneratedMessage {
  factory GetWorkScheduleSettingsResponse({
    WorkScheduleSettings? settings,
    $core.int? pendingLeaveCount,
    $core.int? pendingSwapCount,
  }) {
    final result = GetWorkScheduleSettingsResponse._();
    if (settings != null) result.settings = settings;
    if (pendingLeaveCount != null) result.pendingLeaveCount = pendingLeaveCount;
    if (pendingSwapCount != null) result.pendingSwapCount = pendingSwapCount;
    return result;
  }

  GetWorkScheduleSettingsResponse._();

  factory GetWorkScheduleSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWorkScheduleSettingsResponse()..mergeFromBuffer(data, registry);
  factory GetWorkScheduleSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetWorkScheduleSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetWorkScheduleSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetWorkScheduleSettingsResponse.$_createMessage)
    ..aOM<WorkScheduleSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: WorkScheduleSettings.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'pendingLeaveCount')
    ..aI(3, _omitFieldNames ? '' : 'pendingSwapCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWorkScheduleSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetWorkScheduleSettingsResponse copyWith(
          void Function(GetWorkScheduleSettingsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetWorkScheduleSettingsResponse))
          as GetWorkScheduleSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetWorkScheduleSettingsResponse() / GetWorkScheduleSettingsResponse.new instead')
  static GetWorkScheduleSettingsResponse create() =>
      GetWorkScheduleSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetWorkScheduleSettingsResponse._();
  @$core.override
  GetWorkScheduleSettingsResponse createEmptyInstance() =>
      GetWorkScheduleSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetWorkScheduleSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetWorkScheduleSettingsResponse>(
          GetWorkScheduleSettingsResponse.$_createMessage);
  static GetWorkScheduleSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WorkScheduleSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(WorkScheduleSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  WorkScheduleSettings ensureSettings() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get pendingLeaveCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set pendingLeaveCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPendingLeaveCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearPendingLeaveCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get pendingSwapCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set pendingSwapCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPendingSwapCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearPendingSwapCount() => $_clearField(3);
}

class UpdateWorkScheduleSettingsRequest extends $pb.GeneratedMessage {
  factory UpdateWorkScheduleSettingsRequest({
    WorkScheduleSettings? settings,
  }) {
    final result = UpdateWorkScheduleSettingsRequest._();
    if (settings != null) result.settings = settings;
    return result;
  }

  UpdateWorkScheduleSettingsRequest._();

  factory UpdateWorkScheduleSettingsRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkScheduleSettingsRequest()..mergeFromBuffer(data, registry);
  factory UpdateWorkScheduleSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkScheduleSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateWorkScheduleSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateWorkScheduleSettingsRequest.$_createMessage)
    ..aOM<WorkScheduleSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: WorkScheduleSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkScheduleSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkScheduleSettingsRequest copyWith(
          void Function(UpdateWorkScheduleSettingsRequest) updates) =>
      super.copyWith((message) =>
              updates(message as UpdateWorkScheduleSettingsRequest))
          as UpdateWorkScheduleSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateWorkScheduleSettingsRequest() / UpdateWorkScheduleSettingsRequest.new instead')
  static UpdateWorkScheduleSettingsRequest create() =>
      UpdateWorkScheduleSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateWorkScheduleSettingsRequest._();
  @$core.override
  UpdateWorkScheduleSettingsRequest createEmptyInstance() =>
      UpdateWorkScheduleSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateWorkScheduleSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateWorkScheduleSettingsRequest>(
          UpdateWorkScheduleSettingsRequest.$_createMessage);
  static UpdateWorkScheduleSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  WorkScheduleSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(WorkScheduleSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  WorkScheduleSettings ensureSettings() => $_ensure(0);
}

class UpdateWorkScheduleSettingsResponse extends $pb.GeneratedMessage {
  factory UpdateWorkScheduleSettingsResponse({
    WorkScheduleSettings? settings,
  }) {
    final result = UpdateWorkScheduleSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  UpdateWorkScheduleSettingsResponse._();

  factory UpdateWorkScheduleSettingsResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkScheduleSettingsResponse()..mergeFromBuffer(data, registry);
  factory UpdateWorkScheduleSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkScheduleSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateWorkScheduleSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateWorkScheduleSettingsResponse.$_createMessage)
    ..aOM<WorkScheduleSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: WorkScheduleSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkScheduleSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkScheduleSettingsResponse copyWith(
          void Function(UpdateWorkScheduleSettingsResponse) updates) =>
      super.copyWith((message) =>
              updates(message as UpdateWorkScheduleSettingsResponse))
          as UpdateWorkScheduleSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateWorkScheduleSettingsResponse() / UpdateWorkScheduleSettingsResponse.new instead')
  static UpdateWorkScheduleSettingsResponse create() =>
      UpdateWorkScheduleSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateWorkScheduleSettingsResponse._();
  @$core.override
  UpdateWorkScheduleSettingsResponse createEmptyInstance() =>
      UpdateWorkScheduleSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateWorkScheduleSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateWorkScheduleSettingsResponse>(
          UpdateWorkScheduleSettingsResponse.$_createMessage);
  static UpdateWorkScheduleSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WorkScheduleSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(WorkScheduleSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  WorkScheduleSettings ensureSettings() => $_ensure(0);
}

class WorkShiftTemplate extends $pb.GeneratedMessage {
  factory WorkShiftTemplate({
    $core.String? id,
    $core.String? name,
    $core.String? startTime,
    $core.String? endTime,
    $core.String? color,
    $core.bool? isActive,
  }) {
    final result = WorkShiftTemplate._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (color != null) result.color = color;
    if (isActive != null) result.isActive = isActive;
    return result;
  }

  WorkShiftTemplate._();

  factory WorkShiftTemplate.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkShiftTemplate()..mergeFromBuffer(data, registry);
  factory WorkShiftTemplate.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkShiftTemplate()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WorkShiftTemplate',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: WorkShiftTemplate.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'startTime')
    ..aOS(4, _omitFieldNames ? '' : 'endTime')
    ..aOS(5, _omitFieldNames ? '' : 'color')
    ..aOB(6, _omitFieldNames ? '' : 'isActive')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkShiftTemplate clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkShiftTemplate copyWith(void Function(WorkShiftTemplate) updates) =>
      super.copyWith((message) => updates(message as WorkShiftTemplate))
          as WorkShiftTemplate;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WorkShiftTemplate() / WorkShiftTemplate.new instead')
  static WorkShiftTemplate create() => WorkShiftTemplate._();
  static $pb.GeneratedMessage $_createMessage() => WorkShiftTemplate._();
  @$core.override
  WorkShiftTemplate createEmptyInstance() => WorkShiftTemplate._();
  @$core.pragma('dart2js:noInline')
  static WorkShiftTemplate getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WorkShiftTemplate>(
          WorkShiftTemplate.$_createMessage);
  static WorkShiftTemplate? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get startTime => $_getSZ(2);
  @$pb.TagNumber(3)
  set startTime($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStartTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartTime() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get endTime => $_getSZ(3);
  @$pb.TagNumber(4)
  set endTime($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEndTime() => $_has(3);
  @$pb.TagNumber(4)
  void clearEndTime() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get color => $_getSZ(4);
  @$pb.TagNumber(5)
  set color($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasColor() => $_has(4);
  @$pb.TagNumber(5)
  void clearColor() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isActive => $_getBF(5);
  @$pb.TagNumber(6)
  set isActive($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsActive() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsActive() => $_clearField(6);
}

class ListWorkShiftTemplatesRequest extends $pb.GeneratedMessage {
  factory ListWorkShiftTemplatesRequest({
    $core.bool? onlyActive,
  }) {
    final result = ListWorkShiftTemplatesRequest._();
    if (onlyActive != null) result.onlyActive = onlyActive;
    return result;
  }

  ListWorkShiftTemplatesRequest._();

  factory ListWorkShiftTemplatesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkShiftTemplatesRequest()..mergeFromBuffer(data, registry);
  factory ListWorkShiftTemplatesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkShiftTemplatesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWorkShiftTemplatesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListWorkShiftTemplatesRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'onlyActive')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkShiftTemplatesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkShiftTemplatesRequest copyWith(
          void Function(ListWorkShiftTemplatesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListWorkShiftTemplatesRequest))
          as ListWorkShiftTemplatesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListWorkShiftTemplatesRequest() / ListWorkShiftTemplatesRequest.new instead')
  static ListWorkShiftTemplatesRequest create() =>
      ListWorkShiftTemplatesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListWorkShiftTemplatesRequest._();
  @$core.override
  ListWorkShiftTemplatesRequest createEmptyInstance() =>
      ListWorkShiftTemplatesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListWorkShiftTemplatesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWorkShiftTemplatesRequest>(
          ListWorkShiftTemplatesRequest.$_createMessage);
  static ListWorkShiftTemplatesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get onlyActive => $_getBF(0);
  @$pb.TagNumber(1)
  set onlyActive($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOnlyActive() => $_has(0);
  @$pb.TagNumber(1)
  void clearOnlyActive() => $_clearField(1);
}

class ListWorkShiftTemplatesResponse extends $pb.GeneratedMessage {
  factory ListWorkShiftTemplatesResponse({
    $core.Iterable<WorkShiftTemplate>? templates,
  }) {
    final result = ListWorkShiftTemplatesResponse._();
    if (templates != null) result.templates.addAll(templates);
    return result;
  }

  ListWorkShiftTemplatesResponse._();

  factory ListWorkShiftTemplatesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkShiftTemplatesResponse()..mergeFromBuffer(data, registry);
  factory ListWorkShiftTemplatesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkShiftTemplatesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWorkShiftTemplatesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListWorkShiftTemplatesResponse.$_createMessage)
    ..pPM<WorkShiftTemplate>(1, _omitFieldNames ? '' : 'templates',
        subBuilder: WorkShiftTemplate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkShiftTemplatesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkShiftTemplatesResponse copyWith(
          void Function(ListWorkShiftTemplatesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListWorkShiftTemplatesResponse))
          as ListWorkShiftTemplatesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListWorkShiftTemplatesResponse() / ListWorkShiftTemplatesResponse.new instead')
  static ListWorkShiftTemplatesResponse create() =>
      ListWorkShiftTemplatesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListWorkShiftTemplatesResponse._();
  @$core.override
  ListWorkShiftTemplatesResponse createEmptyInstance() =>
      ListWorkShiftTemplatesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListWorkShiftTemplatesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWorkShiftTemplatesResponse>(
          ListWorkShiftTemplatesResponse.$_createMessage);
  static ListWorkShiftTemplatesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<WorkShiftTemplate> get templates => $_getList(0);
}

class CreateWorkShiftTemplateRequest extends $pb.GeneratedMessage {
  factory CreateWorkShiftTemplateRequest({
    $core.String? name,
    $core.String? startTime,
    $core.String? endTime,
    $core.String? color,
  }) {
    final result = CreateWorkShiftTemplateRequest._();
    if (name != null) result.name = name;
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (color != null) result.color = color;
    return result;
  }

  CreateWorkShiftTemplateRequest._();

  factory CreateWorkShiftTemplateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkShiftTemplateRequest()..mergeFromBuffer(data, registry);
  factory CreateWorkShiftTemplateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkShiftTemplateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWorkShiftTemplateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateWorkShiftTemplateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'startTime')
    ..aOS(3, _omitFieldNames ? '' : 'endTime')
    ..aOS(4, _omitFieldNames ? '' : 'color')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkShiftTemplateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkShiftTemplateRequest copyWith(
          void Function(CreateWorkShiftTemplateRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateWorkShiftTemplateRequest))
          as CreateWorkShiftTemplateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateWorkShiftTemplateRequest() / CreateWorkShiftTemplateRequest.new instead')
  static CreateWorkShiftTemplateRequest create() =>
      CreateWorkShiftTemplateRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateWorkShiftTemplateRequest._();
  @$core.override
  CreateWorkShiftTemplateRequest createEmptyInstance() =>
      CreateWorkShiftTemplateRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateWorkShiftTemplateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWorkShiftTemplateRequest>(
          CreateWorkShiftTemplateRequest.$_createMessage);
  static CreateWorkShiftTemplateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get startTime => $_getSZ(1);
  @$pb.TagNumber(2)
  set startTime($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStartTime() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartTime() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get endTime => $_getSZ(2);
  @$pb.TagNumber(3)
  set endTime($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEndTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearEndTime() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get color => $_getSZ(3);
  @$pb.TagNumber(4)
  set color($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasColor() => $_has(3);
  @$pb.TagNumber(4)
  void clearColor() => $_clearField(4);
}

class CreateWorkShiftTemplateResponse extends $pb.GeneratedMessage {
  factory CreateWorkShiftTemplateResponse({
    WorkShiftTemplate? template,
  }) {
    final result = CreateWorkShiftTemplateResponse._();
    if (template != null) result.template = template;
    return result;
  }

  CreateWorkShiftTemplateResponse._();

  factory CreateWorkShiftTemplateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkShiftTemplateResponse()..mergeFromBuffer(data, registry);
  factory CreateWorkShiftTemplateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkShiftTemplateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWorkShiftTemplateResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateWorkShiftTemplateResponse.$_createMessage)
    ..aOM<WorkShiftTemplate>(1, _omitFieldNames ? '' : 'template',
        subBuilder: WorkShiftTemplate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkShiftTemplateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkShiftTemplateResponse copyWith(
          void Function(CreateWorkShiftTemplateResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateWorkShiftTemplateResponse))
          as CreateWorkShiftTemplateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateWorkShiftTemplateResponse() / CreateWorkShiftTemplateResponse.new instead')
  static CreateWorkShiftTemplateResponse create() =>
      CreateWorkShiftTemplateResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateWorkShiftTemplateResponse._();
  @$core.override
  CreateWorkShiftTemplateResponse createEmptyInstance() =>
      CreateWorkShiftTemplateResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateWorkShiftTemplateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWorkShiftTemplateResponse>(
          CreateWorkShiftTemplateResponse.$_createMessage);
  static CreateWorkShiftTemplateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WorkShiftTemplate get template => $_getN(0);
  @$pb.TagNumber(1)
  set template(WorkShiftTemplate value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTemplate() => $_has(0);
  @$pb.TagNumber(1)
  void clearTemplate() => $_clearField(1);
  @$pb.TagNumber(1)
  WorkShiftTemplate ensureTemplate() => $_ensure(0);
}

class UpdateWorkShiftTemplateRequest extends $pb.GeneratedMessage {
  factory UpdateWorkShiftTemplateRequest({
    $core.String? id,
    $core.String? name,
    $core.String? startTime,
    $core.String? endTime,
    $core.String? color,
    $core.bool? isActive,
  }) {
    final result = UpdateWorkShiftTemplateRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (startTime != null) result.startTime = startTime;
    if (endTime != null) result.endTime = endTime;
    if (color != null) result.color = color;
    if (isActive != null) result.isActive = isActive;
    return result;
  }

  UpdateWorkShiftTemplateRequest._();

  factory UpdateWorkShiftTemplateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkShiftTemplateRequest()..mergeFromBuffer(data, registry);
  factory UpdateWorkShiftTemplateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkShiftTemplateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateWorkShiftTemplateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateWorkShiftTemplateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'startTime')
    ..aOS(4, _omitFieldNames ? '' : 'endTime')
    ..aOS(5, _omitFieldNames ? '' : 'color')
    ..aOB(6, _omitFieldNames ? '' : 'isActive')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkShiftTemplateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkShiftTemplateRequest copyWith(
          void Function(UpdateWorkShiftTemplateRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateWorkShiftTemplateRequest))
          as UpdateWorkShiftTemplateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateWorkShiftTemplateRequest() / UpdateWorkShiftTemplateRequest.new instead')
  static UpdateWorkShiftTemplateRequest create() =>
      UpdateWorkShiftTemplateRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateWorkShiftTemplateRequest._();
  @$core.override
  UpdateWorkShiftTemplateRequest createEmptyInstance() =>
      UpdateWorkShiftTemplateRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateWorkShiftTemplateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateWorkShiftTemplateRequest>(
          UpdateWorkShiftTemplateRequest.$_createMessage);
  static UpdateWorkShiftTemplateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get startTime => $_getSZ(2);
  @$pb.TagNumber(3)
  set startTime($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStartTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartTime() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get endTime => $_getSZ(3);
  @$pb.TagNumber(4)
  set endTime($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEndTime() => $_has(3);
  @$pb.TagNumber(4)
  void clearEndTime() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get color => $_getSZ(4);
  @$pb.TagNumber(5)
  set color($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasColor() => $_has(4);
  @$pb.TagNumber(5)
  void clearColor() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isActive => $_getBF(5);
  @$pb.TagNumber(6)
  set isActive($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsActive() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsActive() => $_clearField(6);
}

class UpdateWorkShiftTemplateResponse extends $pb.GeneratedMessage {
  factory UpdateWorkShiftTemplateResponse({
    WorkShiftTemplate? template,
  }) {
    final result = UpdateWorkShiftTemplateResponse._();
    if (template != null) result.template = template;
    return result;
  }

  UpdateWorkShiftTemplateResponse._();

  factory UpdateWorkShiftTemplateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkShiftTemplateResponse()..mergeFromBuffer(data, registry);
  factory UpdateWorkShiftTemplateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkShiftTemplateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateWorkShiftTemplateResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateWorkShiftTemplateResponse.$_createMessage)
    ..aOM<WorkShiftTemplate>(1, _omitFieldNames ? '' : 'template',
        subBuilder: WorkShiftTemplate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkShiftTemplateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkShiftTemplateResponse copyWith(
          void Function(UpdateWorkShiftTemplateResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateWorkShiftTemplateResponse))
          as UpdateWorkShiftTemplateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateWorkShiftTemplateResponse() / UpdateWorkShiftTemplateResponse.new instead')
  static UpdateWorkShiftTemplateResponse create() =>
      UpdateWorkShiftTemplateResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateWorkShiftTemplateResponse._();
  @$core.override
  UpdateWorkShiftTemplateResponse createEmptyInstance() =>
      UpdateWorkShiftTemplateResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateWorkShiftTemplateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateWorkShiftTemplateResponse>(
          UpdateWorkShiftTemplateResponse.$_createMessage);
  static UpdateWorkShiftTemplateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WorkShiftTemplate get template => $_getN(0);
  @$pb.TagNumber(1)
  set template(WorkShiftTemplate value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTemplate() => $_has(0);
  @$pb.TagNumber(1)
  void clearTemplate() => $_clearField(1);
  @$pb.TagNumber(1)
  WorkShiftTemplate ensureTemplate() => $_ensure(0);
}

class WorkEmployeeItem extends $pb.GeneratedMessage {
  factory WorkEmployeeItem({
    $core.String? id,
    $core.String? name,
    $core.String? status,
  }) {
    final result = WorkEmployeeItem._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (status != null) result.status = status;
    return result;
  }

  WorkEmployeeItem._();

  factory WorkEmployeeItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkEmployeeItem()..mergeFromBuffer(data, registry);
  factory WorkEmployeeItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkEmployeeItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WorkEmployeeItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: WorkEmployeeItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkEmployeeItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkEmployeeItem copyWith(void Function(WorkEmployeeItem) updates) =>
      super.copyWith((message) => updates(message as WorkEmployeeItem))
          as WorkEmployeeItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WorkEmployeeItem() / WorkEmployeeItem.new instead')
  static WorkEmployeeItem create() => WorkEmployeeItem._();
  static $pb.GeneratedMessage $_createMessage() => WorkEmployeeItem._();
  @$core.override
  WorkEmployeeItem createEmptyInstance() => WorkEmployeeItem._();
  @$core.pragma('dart2js:noInline')
  static WorkEmployeeItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WorkEmployeeItem>(
          WorkEmployeeItem.$_createMessage);
  static WorkEmployeeItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get status => $_getSZ(2);
  @$pb.TagNumber(3)
  set status($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);
}

class WorkScheduleEntry extends $pb.GeneratedMessage {
  factory WorkScheduleEntry({
    $core.String? id,
    $core.String? employeeId,
    $core.String? employeeName,
    $core.String? employeeStatus,
    $core.String? date,
    $core.String? templateId,
    $core.String? kind,
    $core.String? leaveRequestId,
    $core.String? leaveType,
    $core.String? templateName,
    $core.String? templateColor,
    $core.String? templateStartTime,
    $core.String? templateEndTime,
  }) {
    final result = WorkScheduleEntry._();
    if (id != null) result.id = id;
    if (employeeId != null) result.employeeId = employeeId;
    if (employeeName != null) result.employeeName = employeeName;
    if (employeeStatus != null) result.employeeStatus = employeeStatus;
    if (date != null) result.date = date;
    if (templateId != null) result.templateId = templateId;
    if (kind != null) result.kind = kind;
    if (leaveRequestId != null) result.leaveRequestId = leaveRequestId;
    if (leaveType != null) result.leaveType = leaveType;
    if (templateName != null) result.templateName = templateName;
    if (templateColor != null) result.templateColor = templateColor;
    if (templateStartTime != null) result.templateStartTime = templateStartTime;
    if (templateEndTime != null) result.templateEndTime = templateEndTime;
    return result;
  }

  WorkScheduleEntry._();

  factory WorkScheduleEntry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkScheduleEntry()..mergeFromBuffer(data, registry);
  factory WorkScheduleEntry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkScheduleEntry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WorkScheduleEntry',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: WorkScheduleEntry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'employeeId')
    ..aOS(3, _omitFieldNames ? '' : 'employeeName')
    ..aOS(4, _omitFieldNames ? '' : 'employeeStatus')
    ..aOS(5, _omitFieldNames ? '' : 'date')
    ..aOS(6, _omitFieldNames ? '' : 'templateId')
    ..aOS(7, _omitFieldNames ? '' : 'kind')
    ..aOS(8, _omitFieldNames ? '' : 'leaveRequestId')
    ..aOS(9, _omitFieldNames ? '' : 'leaveType')
    ..aOS(10, _omitFieldNames ? '' : 'templateName')
    ..aOS(11, _omitFieldNames ? '' : 'templateColor')
    ..aOS(12, _omitFieldNames ? '' : 'templateStartTime')
    ..aOS(13, _omitFieldNames ? '' : 'templateEndTime')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkScheduleEntry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkScheduleEntry copyWith(void Function(WorkScheduleEntry) updates) =>
      super.copyWith((message) => updates(message as WorkScheduleEntry))
          as WorkScheduleEntry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WorkScheduleEntry() / WorkScheduleEntry.new instead')
  static WorkScheduleEntry create() => WorkScheduleEntry._();
  static $pb.GeneratedMessage $_createMessage() => WorkScheduleEntry._();
  @$core.override
  WorkScheduleEntry createEmptyInstance() => WorkScheduleEntry._();
  @$core.pragma('dart2js:noInline')
  static WorkScheduleEntry getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WorkScheduleEntry>(
          WorkScheduleEntry.$_createMessage);
  static WorkScheduleEntry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get employeeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set employeeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmployeeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmployeeId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get employeeName => $_getSZ(2);
  @$pb.TagNumber(3)
  set employeeName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmployeeName() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmployeeName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get employeeStatus => $_getSZ(3);
  @$pb.TagNumber(4)
  set employeeStatus($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEmployeeStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearEmployeeStatus() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get date => $_getSZ(4);
  @$pb.TagNumber(5)
  set date($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDate() => $_has(4);
  @$pb.TagNumber(5)
  void clearDate() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get templateId => $_getSZ(5);
  @$pb.TagNumber(6)
  set templateId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTemplateId() => $_has(5);
  @$pb.TagNumber(6)
  void clearTemplateId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get kind => $_getSZ(6);
  @$pb.TagNumber(7)
  set kind($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasKind() => $_has(6);
  @$pb.TagNumber(7)
  void clearKind() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get leaveRequestId => $_getSZ(7);
  @$pb.TagNumber(8)
  set leaveRequestId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLeaveRequestId() => $_has(7);
  @$pb.TagNumber(8)
  void clearLeaveRequestId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get leaveType => $_getSZ(8);
  @$pb.TagNumber(9)
  set leaveType($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasLeaveType() => $_has(8);
  @$pb.TagNumber(9)
  void clearLeaveType() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get templateName => $_getSZ(9);
  @$pb.TagNumber(10)
  set templateName($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTemplateName() => $_has(9);
  @$pb.TagNumber(10)
  void clearTemplateName() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get templateColor => $_getSZ(10);
  @$pb.TagNumber(11)
  set templateColor($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTemplateColor() => $_has(10);
  @$pb.TagNumber(11)
  void clearTemplateColor() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get templateStartTime => $_getSZ(11);
  @$pb.TagNumber(12)
  set templateStartTime($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTemplateStartTime() => $_has(11);
  @$pb.TagNumber(12)
  void clearTemplateStartTime() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get templateEndTime => $_getSZ(12);
  @$pb.TagNumber(13)
  set templateEndTime($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasTemplateEndTime() => $_has(12);
  @$pb.TagNumber(13)
  void clearTemplateEndTime() => $_clearField(13);
}

class WorkHoliday extends $pb.GeneratedMessage {
  factory WorkHoliday({
    $core.String? id,
    $core.String? date,
    $core.String? name,
    $core.String? note,
    $core.bool? repeatYearly,
  }) {
    final result = WorkHoliday._();
    if (id != null) result.id = id;
    if (date != null) result.date = date;
    if (name != null) result.name = name;
    if (note != null) result.note = note;
    if (repeatYearly != null) result.repeatYearly = repeatYearly;
    return result;
  }

  WorkHoliday._();

  factory WorkHoliday.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkHoliday()..mergeFromBuffer(data, registry);
  factory WorkHoliday.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkHoliday()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WorkHoliday',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: WorkHoliday.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'date')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'note')
    ..aOB(5, _omitFieldNames ? '' : 'repeatYearly')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkHoliday clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkHoliday copyWith(void Function(WorkHoliday) updates) =>
      super.copyWith((message) => updates(message as WorkHoliday))
          as WorkHoliday;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WorkHoliday() / WorkHoliday.new instead')
  static WorkHoliday create() => WorkHoliday._();
  static $pb.GeneratedMessage $_createMessage() => WorkHoliday._();
  @$core.override
  WorkHoliday createEmptyInstance() => WorkHoliday._();
  @$core.pragma('dart2js:noInline')
  static WorkHoliday getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WorkHoliday>(
          WorkHoliday.$_createMessage);
  static WorkHoliday? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get date => $_getSZ(1);
  @$pb.TagNumber(2)
  set date($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get note => $_getSZ(3);
  @$pb.TagNumber(4)
  set note($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNote() => $_has(3);
  @$pb.TagNumber(4)
  void clearNote() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get repeatYearly => $_getBF(4);
  @$pb.TagNumber(5)
  set repeatYearly($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRepeatYearly() => $_has(4);
  @$pb.TagNumber(5)
  void clearRepeatYearly() => $_clearField(5);
}

class ListWorkSchedulesRequest extends $pb.GeneratedMessage {
  factory ListWorkSchedulesRequest({
    $core.String? fromDate,
    $core.String? toDate,
  }) {
    final result = ListWorkSchedulesRequest._();
    if (fromDate != null) result.fromDate = fromDate;
    if (toDate != null) result.toDate = toDate;
    return result;
  }

  ListWorkSchedulesRequest._();

  factory ListWorkSchedulesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkSchedulesRequest()..mergeFromBuffer(data, registry);
  factory ListWorkSchedulesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkSchedulesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWorkSchedulesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListWorkSchedulesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'fromDate')
    ..aOS(2, _omitFieldNames ? '' : 'toDate')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkSchedulesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkSchedulesRequest copyWith(
          void Function(ListWorkSchedulesRequest) updates) =>
      super.copyWith((message) => updates(message as ListWorkSchedulesRequest))
          as ListWorkSchedulesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListWorkSchedulesRequest() / ListWorkSchedulesRequest.new instead')
  static ListWorkSchedulesRequest create() => ListWorkSchedulesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListWorkSchedulesRequest._();
  @$core.override
  ListWorkSchedulesRequest createEmptyInstance() =>
      ListWorkSchedulesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListWorkSchedulesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWorkSchedulesRequest>(
          ListWorkSchedulesRequest.$_createMessage);
  static ListWorkSchedulesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fromDate => $_getSZ(0);
  @$pb.TagNumber(1)
  set fromDate($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFromDate() => $_has(0);
  @$pb.TagNumber(1)
  void clearFromDate() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get toDate => $_getSZ(1);
  @$pb.TagNumber(2)
  set toDate($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearToDate() => $_clearField(2);
}

class ListWorkSchedulesResponse extends $pb.GeneratedMessage {
  factory ListWorkSchedulesResponse({
    $core.Iterable<WorkEmployeeItem>? employees,
    $core.Iterable<WorkScheduleEntry>? schedules,
    $core.Iterable<WorkHoliday>? holidays,
  }) {
    final result = ListWorkSchedulesResponse._();
    if (employees != null) result.employees.addAll(employees);
    if (schedules != null) result.schedules.addAll(schedules);
    if (holidays != null) result.holidays.addAll(holidays);
    return result;
  }

  ListWorkSchedulesResponse._();

  factory ListWorkSchedulesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkSchedulesResponse()..mergeFromBuffer(data, registry);
  factory ListWorkSchedulesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkSchedulesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWorkSchedulesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListWorkSchedulesResponse.$_createMessage)
    ..pPM<WorkEmployeeItem>(1, _omitFieldNames ? '' : 'employees',
        subBuilder: WorkEmployeeItem.$_createMessage)
    ..pPM<WorkScheduleEntry>(2, _omitFieldNames ? '' : 'schedules',
        subBuilder: WorkScheduleEntry.$_createMessage)
    ..pPM<WorkHoliday>(3, _omitFieldNames ? '' : 'holidays',
        subBuilder: WorkHoliday.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkSchedulesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkSchedulesResponse copyWith(
          void Function(ListWorkSchedulesResponse) updates) =>
      super.copyWith((message) => updates(message as ListWorkSchedulesResponse))
          as ListWorkSchedulesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListWorkSchedulesResponse() / ListWorkSchedulesResponse.new instead')
  static ListWorkSchedulesResponse create() => ListWorkSchedulesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListWorkSchedulesResponse._();
  @$core.override
  ListWorkSchedulesResponse createEmptyInstance() =>
      ListWorkSchedulesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListWorkSchedulesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWorkSchedulesResponse>(
          ListWorkSchedulesResponse.$_createMessage);
  static ListWorkSchedulesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<WorkEmployeeItem> get employees => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<WorkScheduleEntry> get schedules => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<WorkHoliday> get holidays => $_getList(2);
}

class WorkScheduleMutation extends $pb.GeneratedMessage {
  factory WorkScheduleMutation({
    $core.String? employeeId,
    $core.String? date,
    $core.String? kind,
    $core.String? templateId,
  }) {
    final result = WorkScheduleMutation._();
    if (employeeId != null) result.employeeId = employeeId;
    if (date != null) result.date = date;
    if (kind != null) result.kind = kind;
    if (templateId != null) result.templateId = templateId;
    return result;
  }

  WorkScheduleMutation._();

  factory WorkScheduleMutation.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkScheduleMutation()..mergeFromBuffer(data, registry);
  factory WorkScheduleMutation.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorkScheduleMutation()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WorkScheduleMutation',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: WorkScheduleMutation.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'employeeId')
    ..aOS(2, _omitFieldNames ? '' : 'date')
    ..aOS(3, _omitFieldNames ? '' : 'kind')
    ..aOS(4, _omitFieldNames ? '' : 'templateId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkScheduleMutation clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorkScheduleMutation copyWith(void Function(WorkScheduleMutation) updates) =>
      super.copyWith((message) => updates(message as WorkScheduleMutation))
          as WorkScheduleMutation;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use WorkScheduleMutation() / WorkScheduleMutation.new instead')
  static WorkScheduleMutation create() => WorkScheduleMutation._();
  static $pb.GeneratedMessage $_createMessage() => WorkScheduleMutation._();
  @$core.override
  WorkScheduleMutation createEmptyInstance() => WorkScheduleMutation._();
  @$core.pragma('dart2js:noInline')
  static WorkScheduleMutation getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WorkScheduleMutation>(
          WorkScheduleMutation.$_createMessage);
  static WorkScheduleMutation? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get employeeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set employeeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployeeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployeeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get date => $_getSZ(1);
  @$pb.TagNumber(2)
  set date($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get kind => $_getSZ(2);
  @$pb.TagNumber(3)
  set kind($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKind() => $_has(2);
  @$pb.TagNumber(3)
  void clearKind() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get templateId => $_getSZ(3);
  @$pb.TagNumber(4)
  set templateId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTemplateId() => $_has(3);
  @$pb.TagNumber(4)
  void clearTemplateId() => $_clearField(4);
}

class UpsertWorkSchedulesRequest extends $pb.GeneratedMessage {
  factory UpsertWorkSchedulesRequest({
    $core.Iterable<WorkScheduleMutation>? items,
  }) {
    final result = UpsertWorkSchedulesRequest._();
    if (items != null) result.items.addAll(items);
    return result;
  }

  UpsertWorkSchedulesRequest._();

  factory UpsertWorkSchedulesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpsertWorkSchedulesRequest()..mergeFromBuffer(data, registry);
  factory UpsertWorkSchedulesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpsertWorkSchedulesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpsertWorkSchedulesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpsertWorkSchedulesRequest.$_createMessage)
    ..pPM<WorkScheduleMutation>(1, _omitFieldNames ? '' : 'items',
        subBuilder: WorkScheduleMutation.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpsertWorkSchedulesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpsertWorkSchedulesRequest copyWith(
          void Function(UpsertWorkSchedulesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpsertWorkSchedulesRequest))
          as UpsertWorkSchedulesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpsertWorkSchedulesRequest() / UpsertWorkSchedulesRequest.new instead')
  static UpsertWorkSchedulesRequest create() => UpsertWorkSchedulesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpsertWorkSchedulesRequest._();
  @$core.override
  UpsertWorkSchedulesRequest createEmptyInstance() =>
      UpsertWorkSchedulesRequest._();
  @$core.pragma('dart2js:noInline')
  static UpsertWorkSchedulesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpsertWorkSchedulesRequest>(
          UpsertWorkSchedulesRequest.$_createMessage);
  static UpsertWorkSchedulesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<WorkScheduleMutation> get items => $_getList(0);
}

class UpsertWorkSchedulesResponse extends $pb.GeneratedMessage {
  factory UpsertWorkSchedulesResponse({
    $core.Iterable<WorkScheduleEntry>? schedules,
    $core.Iterable<$core.String>? warnings,
  }) {
    final result = UpsertWorkSchedulesResponse._();
    if (schedules != null) result.schedules.addAll(schedules);
    if (warnings != null) result.warnings.addAll(warnings);
    return result;
  }

  UpsertWorkSchedulesResponse._();

  factory UpsertWorkSchedulesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpsertWorkSchedulesResponse()..mergeFromBuffer(data, registry);
  factory UpsertWorkSchedulesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpsertWorkSchedulesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpsertWorkSchedulesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpsertWorkSchedulesResponse.$_createMessage)
    ..pPM<WorkScheduleEntry>(1, _omitFieldNames ? '' : 'schedules',
        subBuilder: WorkScheduleEntry.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'warnings')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpsertWorkSchedulesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpsertWorkSchedulesResponse copyWith(
          void Function(UpsertWorkSchedulesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpsertWorkSchedulesResponse))
          as UpsertWorkSchedulesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpsertWorkSchedulesResponse() / UpsertWorkSchedulesResponse.new instead')
  static UpsertWorkSchedulesResponse create() =>
      UpsertWorkSchedulesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpsertWorkSchedulesResponse._();
  @$core.override
  UpsertWorkSchedulesResponse createEmptyInstance() =>
      UpsertWorkSchedulesResponse._();
  @$core.pragma('dart2js:noInline')
  static UpsertWorkSchedulesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpsertWorkSchedulesResponse>(
          UpsertWorkSchedulesResponse.$_createMessage);
  static UpsertWorkSchedulesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<WorkScheduleEntry> get schedules => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get warnings => $_getList(1);
}

class CopyLastWeekSchedulesRequest extends $pb.GeneratedMessage {
  factory CopyLastWeekSchedulesRequest({
    $core.String? targetFromDate,
  }) {
    final result = CopyLastWeekSchedulesRequest._();
    if (targetFromDate != null) result.targetFromDate = targetFromDate;
    return result;
  }

  CopyLastWeekSchedulesRequest._();

  factory CopyLastWeekSchedulesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CopyLastWeekSchedulesRequest()..mergeFromBuffer(data, registry);
  factory CopyLastWeekSchedulesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CopyLastWeekSchedulesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CopyLastWeekSchedulesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CopyLastWeekSchedulesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'targetFromDate')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CopyLastWeekSchedulesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CopyLastWeekSchedulesRequest copyWith(
          void Function(CopyLastWeekSchedulesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CopyLastWeekSchedulesRequest))
          as CopyLastWeekSchedulesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CopyLastWeekSchedulesRequest() / CopyLastWeekSchedulesRequest.new instead')
  static CopyLastWeekSchedulesRequest create() =>
      CopyLastWeekSchedulesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CopyLastWeekSchedulesRequest._();
  @$core.override
  CopyLastWeekSchedulesRequest createEmptyInstance() =>
      CopyLastWeekSchedulesRequest._();
  @$core.pragma('dart2js:noInline')
  static CopyLastWeekSchedulesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CopyLastWeekSchedulesRequest>(
          CopyLastWeekSchedulesRequest.$_createMessage);
  static CopyLastWeekSchedulesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get targetFromDate => $_getSZ(0);
  @$pb.TagNumber(1)
  set targetFromDate($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTargetFromDate() => $_has(0);
  @$pb.TagNumber(1)
  void clearTargetFromDate() => $_clearField(1);
}

class CopyLastWeekSchedulesResponse extends $pb.GeneratedMessage {
  factory CopyLastWeekSchedulesResponse({
    $core.int? copiedCount,
    $core.int? skippedCount,
  }) {
    final result = CopyLastWeekSchedulesResponse._();
    if (copiedCount != null) result.copiedCount = copiedCount;
    if (skippedCount != null) result.skippedCount = skippedCount;
    return result;
  }

  CopyLastWeekSchedulesResponse._();

  factory CopyLastWeekSchedulesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CopyLastWeekSchedulesResponse()..mergeFromBuffer(data, registry);
  factory CopyLastWeekSchedulesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CopyLastWeekSchedulesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CopyLastWeekSchedulesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CopyLastWeekSchedulesResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'copiedCount')
    ..aI(2, _omitFieldNames ? '' : 'skippedCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CopyLastWeekSchedulesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CopyLastWeekSchedulesResponse copyWith(
          void Function(CopyLastWeekSchedulesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CopyLastWeekSchedulesResponse))
          as CopyLastWeekSchedulesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CopyLastWeekSchedulesResponse() / CopyLastWeekSchedulesResponse.new instead')
  static CopyLastWeekSchedulesResponse create() =>
      CopyLastWeekSchedulesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CopyLastWeekSchedulesResponse._();
  @$core.override
  CopyLastWeekSchedulesResponse createEmptyInstance() =>
      CopyLastWeekSchedulesResponse._();
  @$core.pragma('dart2js:noInline')
  static CopyLastWeekSchedulesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CopyLastWeekSchedulesResponse>(
          CopyLastWeekSchedulesResponse.$_createMessage);
  static CopyLastWeekSchedulesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get copiedCount => $_getIZ(0);
  @$pb.TagNumber(1)
  set copiedCount($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCopiedCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCopiedCount() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get skippedCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set skippedCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSkippedCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearSkippedCount() => $_clearField(2);
}

class ListWorkHolidaysRequest extends $pb.GeneratedMessage {
  factory ListWorkHolidaysRequest({
    $core.int? year,
  }) {
    final result = ListWorkHolidaysRequest._();
    if (year != null) result.year = year;
    return result;
  }

  ListWorkHolidaysRequest._();

  factory ListWorkHolidaysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkHolidaysRequest()..mergeFromBuffer(data, registry);
  factory ListWorkHolidaysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkHolidaysRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWorkHolidaysRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListWorkHolidaysRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'year')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkHolidaysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkHolidaysRequest copyWith(
          void Function(ListWorkHolidaysRequest) updates) =>
      super.copyWith((message) => updates(message as ListWorkHolidaysRequest))
          as ListWorkHolidaysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListWorkHolidaysRequest() / ListWorkHolidaysRequest.new instead')
  static ListWorkHolidaysRequest create() => ListWorkHolidaysRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListWorkHolidaysRequest._();
  @$core.override
  ListWorkHolidaysRequest createEmptyInstance() => ListWorkHolidaysRequest._();
  @$core.pragma('dart2js:noInline')
  static ListWorkHolidaysRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWorkHolidaysRequest>(
          ListWorkHolidaysRequest.$_createMessage);
  static ListWorkHolidaysRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get year => $_getIZ(0);
  @$pb.TagNumber(1)
  set year($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasYear() => $_has(0);
  @$pb.TagNumber(1)
  void clearYear() => $_clearField(1);
}

class ListWorkHolidaysResponse extends $pb.GeneratedMessage {
  factory ListWorkHolidaysResponse({
    $core.Iterable<WorkHoliday>? holidays,
  }) {
    final result = ListWorkHolidaysResponse._();
    if (holidays != null) result.holidays.addAll(holidays);
    return result;
  }

  ListWorkHolidaysResponse._();

  factory ListWorkHolidaysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkHolidaysResponse()..mergeFromBuffer(data, registry);
  factory ListWorkHolidaysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListWorkHolidaysResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListWorkHolidaysResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListWorkHolidaysResponse.$_createMessage)
    ..pPM<WorkHoliday>(1, _omitFieldNames ? '' : 'holidays',
        subBuilder: WorkHoliday.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkHolidaysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListWorkHolidaysResponse copyWith(
          void Function(ListWorkHolidaysResponse) updates) =>
      super.copyWith((message) => updates(message as ListWorkHolidaysResponse))
          as ListWorkHolidaysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListWorkHolidaysResponse() / ListWorkHolidaysResponse.new instead')
  static ListWorkHolidaysResponse create() => ListWorkHolidaysResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListWorkHolidaysResponse._();
  @$core.override
  ListWorkHolidaysResponse createEmptyInstance() =>
      ListWorkHolidaysResponse._();
  @$core.pragma('dart2js:noInline')
  static ListWorkHolidaysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListWorkHolidaysResponse>(
          ListWorkHolidaysResponse.$_createMessage);
  static ListWorkHolidaysResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<WorkHoliday> get holidays => $_getList(0);
}

class CreateWorkHolidayRequest extends $pb.GeneratedMessage {
  factory CreateWorkHolidayRequest({
    $core.String? date,
    $core.String? name,
    $core.String? note,
    $core.bool? repeatYearly,
  }) {
    final result = CreateWorkHolidayRequest._();
    if (date != null) result.date = date;
    if (name != null) result.name = name;
    if (note != null) result.note = note;
    if (repeatYearly != null) result.repeatYearly = repeatYearly;
    return result;
  }

  CreateWorkHolidayRequest._();

  factory CreateWorkHolidayRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkHolidayRequest()..mergeFromBuffer(data, registry);
  factory CreateWorkHolidayRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkHolidayRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWorkHolidayRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateWorkHolidayRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'date')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..aOB(4, _omitFieldNames ? '' : 'repeatYearly')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkHolidayRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkHolidayRequest copyWith(
          void Function(CreateWorkHolidayRequest) updates) =>
      super.copyWith((message) => updates(message as CreateWorkHolidayRequest))
          as CreateWorkHolidayRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateWorkHolidayRequest() / CreateWorkHolidayRequest.new instead')
  static CreateWorkHolidayRequest create() => CreateWorkHolidayRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateWorkHolidayRequest._();
  @$core.override
  CreateWorkHolidayRequest createEmptyInstance() =>
      CreateWorkHolidayRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateWorkHolidayRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWorkHolidayRequest>(
          CreateWorkHolidayRequest.$_createMessage);
  static CreateWorkHolidayRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get date => $_getSZ(0);
  @$pb.TagNumber(1)
  set date($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDate() => $_has(0);
  @$pb.TagNumber(1)
  void clearDate() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get repeatYearly => $_getBF(3);
  @$pb.TagNumber(4)
  set repeatYearly($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRepeatYearly() => $_has(3);
  @$pb.TagNumber(4)
  void clearRepeatYearly() => $_clearField(4);
}

class CreateWorkHolidayResponse extends $pb.GeneratedMessage {
  factory CreateWorkHolidayResponse({
    WorkHoliday? holiday,
  }) {
    final result = CreateWorkHolidayResponse._();
    if (holiday != null) result.holiday = holiday;
    return result;
  }

  CreateWorkHolidayResponse._();

  factory CreateWorkHolidayResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkHolidayResponse()..mergeFromBuffer(data, registry);
  factory CreateWorkHolidayResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateWorkHolidayResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateWorkHolidayResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateWorkHolidayResponse.$_createMessage)
    ..aOM<WorkHoliday>(1, _omitFieldNames ? '' : 'holiday',
        subBuilder: WorkHoliday.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkHolidayResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateWorkHolidayResponse copyWith(
          void Function(CreateWorkHolidayResponse) updates) =>
      super.copyWith((message) => updates(message as CreateWorkHolidayResponse))
          as CreateWorkHolidayResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateWorkHolidayResponse() / CreateWorkHolidayResponse.new instead')
  static CreateWorkHolidayResponse create() => CreateWorkHolidayResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateWorkHolidayResponse._();
  @$core.override
  CreateWorkHolidayResponse createEmptyInstance() =>
      CreateWorkHolidayResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateWorkHolidayResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateWorkHolidayResponse>(
          CreateWorkHolidayResponse.$_createMessage);
  static CreateWorkHolidayResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WorkHoliday get holiday => $_getN(0);
  @$pb.TagNumber(1)
  set holiday(WorkHoliday value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasHoliday() => $_has(0);
  @$pb.TagNumber(1)
  void clearHoliday() => $_clearField(1);
  @$pb.TagNumber(1)
  WorkHoliday ensureHoliday() => $_ensure(0);
}

class UpdateWorkHolidayRequest extends $pb.GeneratedMessage {
  factory UpdateWorkHolidayRequest({
    $core.String? id,
    $core.String? date,
    $core.String? name,
    $core.String? note,
    $core.bool? repeatYearly,
  }) {
    final result = UpdateWorkHolidayRequest._();
    if (id != null) result.id = id;
    if (date != null) result.date = date;
    if (name != null) result.name = name;
    if (note != null) result.note = note;
    if (repeatYearly != null) result.repeatYearly = repeatYearly;
    return result;
  }

  UpdateWorkHolidayRequest._();

  factory UpdateWorkHolidayRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkHolidayRequest()..mergeFromBuffer(data, registry);
  factory UpdateWorkHolidayRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkHolidayRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateWorkHolidayRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateWorkHolidayRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'date')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'note')
    ..aOB(5, _omitFieldNames ? '' : 'repeatYearly')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkHolidayRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkHolidayRequest copyWith(
          void Function(UpdateWorkHolidayRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateWorkHolidayRequest))
          as UpdateWorkHolidayRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateWorkHolidayRequest() / UpdateWorkHolidayRequest.new instead')
  static UpdateWorkHolidayRequest create() => UpdateWorkHolidayRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateWorkHolidayRequest._();
  @$core.override
  UpdateWorkHolidayRequest createEmptyInstance() =>
      UpdateWorkHolidayRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateWorkHolidayRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateWorkHolidayRequest>(
          UpdateWorkHolidayRequest.$_createMessage);
  static UpdateWorkHolidayRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get date => $_getSZ(1);
  @$pb.TagNumber(2)
  set date($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get note => $_getSZ(3);
  @$pb.TagNumber(4)
  set note($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNote() => $_has(3);
  @$pb.TagNumber(4)
  void clearNote() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get repeatYearly => $_getBF(4);
  @$pb.TagNumber(5)
  set repeatYearly($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRepeatYearly() => $_has(4);
  @$pb.TagNumber(5)
  void clearRepeatYearly() => $_clearField(5);
}

class UpdateWorkHolidayResponse extends $pb.GeneratedMessage {
  factory UpdateWorkHolidayResponse({
    WorkHoliday? holiday,
  }) {
    final result = UpdateWorkHolidayResponse._();
    if (holiday != null) result.holiday = holiday;
    return result;
  }

  UpdateWorkHolidayResponse._();

  factory UpdateWorkHolidayResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkHolidayResponse()..mergeFromBuffer(data, registry);
  factory UpdateWorkHolidayResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateWorkHolidayResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateWorkHolidayResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateWorkHolidayResponse.$_createMessage)
    ..aOM<WorkHoliday>(1, _omitFieldNames ? '' : 'holiday',
        subBuilder: WorkHoliday.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkHolidayResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateWorkHolidayResponse copyWith(
          void Function(UpdateWorkHolidayResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateWorkHolidayResponse))
          as UpdateWorkHolidayResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateWorkHolidayResponse() / UpdateWorkHolidayResponse.new instead')
  static UpdateWorkHolidayResponse create() => UpdateWorkHolidayResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateWorkHolidayResponse._();
  @$core.override
  UpdateWorkHolidayResponse createEmptyInstance() =>
      UpdateWorkHolidayResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateWorkHolidayResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateWorkHolidayResponse>(
          UpdateWorkHolidayResponse.$_createMessage);
  static UpdateWorkHolidayResponse? _defaultInstance;

  @$pb.TagNumber(1)
  WorkHoliday get holiday => $_getN(0);
  @$pb.TagNumber(1)
  set holiday(WorkHoliday value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasHoliday() => $_has(0);
  @$pb.TagNumber(1)
  void clearHoliday() => $_clearField(1);
  @$pb.TagNumber(1)
  WorkHoliday ensureHoliday() => $_ensure(0);
}

class DeleteWorkHolidayRequest extends $pb.GeneratedMessage {
  factory DeleteWorkHolidayRequest({
    $core.String? id,
  }) {
    final result = DeleteWorkHolidayRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteWorkHolidayRequest._();

  factory DeleteWorkHolidayRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteWorkHolidayRequest()..mergeFromBuffer(data, registry);
  factory DeleteWorkHolidayRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteWorkHolidayRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteWorkHolidayRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DeleteWorkHolidayRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteWorkHolidayRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteWorkHolidayRequest copyWith(
          void Function(DeleteWorkHolidayRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteWorkHolidayRequest))
          as DeleteWorkHolidayRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteWorkHolidayRequest() / DeleteWorkHolidayRequest.new instead')
  static DeleteWorkHolidayRequest create() => DeleteWorkHolidayRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteWorkHolidayRequest._();
  @$core.override
  DeleteWorkHolidayRequest createEmptyInstance() =>
      DeleteWorkHolidayRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteWorkHolidayRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteWorkHolidayRequest>(
          DeleteWorkHolidayRequest.$_createMessage);
  static DeleteWorkHolidayRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteWorkHolidayResponse extends $pb.GeneratedMessage {
  factory DeleteWorkHolidayResponse() => DeleteWorkHolidayResponse._();

  DeleteWorkHolidayResponse._();

  factory DeleteWorkHolidayResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteWorkHolidayResponse()..mergeFromBuffer(data, registry);
  factory DeleteWorkHolidayResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteWorkHolidayResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteWorkHolidayResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DeleteWorkHolidayResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteWorkHolidayResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteWorkHolidayResponse copyWith(
          void Function(DeleteWorkHolidayResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteWorkHolidayResponse))
          as DeleteWorkHolidayResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteWorkHolidayResponse() / DeleteWorkHolidayResponse.new instead')
  static DeleteWorkHolidayResponse create() => DeleteWorkHolidayResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteWorkHolidayResponse._();
  @$core.override
  DeleteWorkHolidayResponse createEmptyInstance() =>
      DeleteWorkHolidayResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteWorkHolidayResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteWorkHolidayResponse>(
          DeleteWorkHolidayResponse.$_createMessage);
  static DeleteWorkHolidayResponse? _defaultInstance;
}

class LeaveRequestItem extends $pb.GeneratedMessage {
  factory LeaveRequestItem({
    $core.String? id,
    $core.String? employeeId,
    $core.String? employeeName,
    $core.String? type,
    $core.String? startDate,
    $core.String? endDate,
    $core.String? reason,
    $core.String? attachmentUrl,
    $core.String? status,
    $core.String? createdBy,
    $core.String? reviewedByName,
    $core.String? reviewNote,
    $core.String? reviewedAt,
    $core.String? createdAt,
  }) {
    final result = LeaveRequestItem._();
    if (id != null) result.id = id;
    if (employeeId != null) result.employeeId = employeeId;
    if (employeeName != null) result.employeeName = employeeName;
    if (type != null) result.type = type;
    if (startDate != null) result.startDate = startDate;
    if (endDate != null) result.endDate = endDate;
    if (reason != null) result.reason = reason;
    if (attachmentUrl != null) result.attachmentUrl = attachmentUrl;
    if (status != null) result.status = status;
    if (createdBy != null) result.createdBy = createdBy;
    if (reviewedByName != null) result.reviewedByName = reviewedByName;
    if (reviewNote != null) result.reviewNote = reviewNote;
    if (reviewedAt != null) result.reviewedAt = reviewedAt;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  LeaveRequestItem._();

  factory LeaveRequestItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveRequestItem()..mergeFromBuffer(data, registry);
  factory LeaveRequestItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveRequestItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveRequestItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: LeaveRequestItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'employeeId')
    ..aOS(3, _omitFieldNames ? '' : 'employeeName')
    ..aOS(4, _omitFieldNames ? '' : 'type')
    ..aOS(5, _omitFieldNames ? '' : 'startDate')
    ..aOS(6, _omitFieldNames ? '' : 'endDate')
    ..aOS(7, _omitFieldNames ? '' : 'reason')
    ..aOS(8, _omitFieldNames ? '' : 'attachmentUrl')
    ..aOS(9, _omitFieldNames ? '' : 'status')
    ..aOS(10, _omitFieldNames ? '' : 'createdBy')
    ..aOS(11, _omitFieldNames ? '' : 'reviewedByName')
    ..aOS(12, _omitFieldNames ? '' : 'reviewNote')
    ..aOS(13, _omitFieldNames ? '' : 'reviewedAt')
    ..aOS(14, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveRequestItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveRequestItem copyWith(void Function(LeaveRequestItem) updates) =>
      super.copyWith((message) => updates(message as LeaveRequestItem))
          as LeaveRequestItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LeaveRequestItem() / LeaveRequestItem.new instead')
  static LeaveRequestItem create() => LeaveRequestItem._();
  static $pb.GeneratedMessage $_createMessage() => LeaveRequestItem._();
  @$core.override
  LeaveRequestItem createEmptyInstance() => LeaveRequestItem._();
  @$core.pragma('dart2js:noInline')
  static LeaveRequestItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LeaveRequestItem>(
          LeaveRequestItem.$_createMessage);
  static LeaveRequestItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get employeeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set employeeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmployeeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmployeeId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get employeeName => $_getSZ(2);
  @$pb.TagNumber(3)
  set employeeName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmployeeName() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmployeeName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get type => $_getSZ(3);
  @$pb.TagNumber(4)
  set type($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasType() => $_has(3);
  @$pb.TagNumber(4)
  void clearType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get startDate => $_getSZ(4);
  @$pb.TagNumber(5)
  set startDate($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStartDate() => $_has(4);
  @$pb.TagNumber(5)
  void clearStartDate() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get endDate => $_getSZ(5);
  @$pb.TagNumber(6)
  set endDate($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEndDate() => $_has(5);
  @$pb.TagNumber(6)
  void clearEndDate() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get reason => $_getSZ(6);
  @$pb.TagNumber(7)
  set reason($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasReason() => $_has(6);
  @$pb.TagNumber(7)
  void clearReason() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get attachmentUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set attachmentUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasAttachmentUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearAttachmentUrl() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get status => $_getSZ(8);
  @$pb.TagNumber(9)
  set status($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearStatus() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get createdBy => $_getSZ(9);
  @$pb.TagNumber(10)
  set createdBy($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCreatedBy() => $_has(9);
  @$pb.TagNumber(10)
  void clearCreatedBy() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get reviewedByName => $_getSZ(10);
  @$pb.TagNumber(11)
  set reviewedByName($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasReviewedByName() => $_has(10);
  @$pb.TagNumber(11)
  void clearReviewedByName() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get reviewNote => $_getSZ(11);
  @$pb.TagNumber(12)
  set reviewNote($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasReviewNote() => $_has(11);
  @$pb.TagNumber(12)
  void clearReviewNote() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get reviewedAt => $_getSZ(12);
  @$pb.TagNumber(13)
  set reviewedAt($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasReviewedAt() => $_has(12);
  @$pb.TagNumber(13)
  void clearReviewedAt() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get createdAt => $_getSZ(13);
  @$pb.TagNumber(14)
  set createdAt($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCreatedAt() => $_has(13);
  @$pb.TagNumber(14)
  void clearCreatedAt() => $_clearField(14);
}

class ListLeaveRequestsRequest extends $pb.GeneratedMessage {
  factory ListLeaveRequestsRequest({
    $core.String? status,
  }) {
    final result = ListLeaveRequestsRequest._();
    if (status != null) result.status = status;
    return result;
  }

  ListLeaveRequestsRequest._();

  factory ListLeaveRequestsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLeaveRequestsRequest()..mergeFromBuffer(data, registry);
  factory ListLeaveRequestsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLeaveRequestsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListLeaveRequestsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListLeaveRequestsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLeaveRequestsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLeaveRequestsRequest copyWith(
          void Function(ListLeaveRequestsRequest) updates) =>
      super.copyWith((message) => updates(message as ListLeaveRequestsRequest))
          as ListLeaveRequestsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListLeaveRequestsRequest() / ListLeaveRequestsRequest.new instead')
  static ListLeaveRequestsRequest create() => ListLeaveRequestsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListLeaveRequestsRequest._();
  @$core.override
  ListLeaveRequestsRequest createEmptyInstance() =>
      ListLeaveRequestsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListLeaveRequestsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListLeaveRequestsRequest>(
          ListLeaveRequestsRequest.$_createMessage);
  static ListLeaveRequestsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class ListLeaveRequestsResponse extends $pb.GeneratedMessage {
  factory ListLeaveRequestsResponse({
    $core.Iterable<LeaveRequestItem>? items,
  }) {
    final result = ListLeaveRequestsResponse._();
    if (items != null) result.items.addAll(items);
    return result;
  }

  ListLeaveRequestsResponse._();

  factory ListLeaveRequestsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLeaveRequestsResponse()..mergeFromBuffer(data, registry);
  factory ListLeaveRequestsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListLeaveRequestsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListLeaveRequestsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListLeaveRequestsResponse.$_createMessage)
    ..pPM<LeaveRequestItem>(1, _omitFieldNames ? '' : 'items',
        subBuilder: LeaveRequestItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLeaveRequestsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListLeaveRequestsResponse copyWith(
          void Function(ListLeaveRequestsResponse) updates) =>
      super.copyWith((message) => updates(message as ListLeaveRequestsResponse))
          as ListLeaveRequestsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListLeaveRequestsResponse() / ListLeaveRequestsResponse.new instead')
  static ListLeaveRequestsResponse create() => ListLeaveRequestsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListLeaveRequestsResponse._();
  @$core.override
  ListLeaveRequestsResponse createEmptyInstance() =>
      ListLeaveRequestsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListLeaveRequestsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListLeaveRequestsResponse>(
          ListLeaveRequestsResponse.$_createMessage);
  static ListLeaveRequestsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<LeaveRequestItem> get items => $_getList(0);
}

class CreateLeaveRequestRequest extends $pb.GeneratedMessage {
  factory CreateLeaveRequestRequest({
    $core.String? employeeId,
    $core.String? type,
    $core.String? startDate,
    $core.String? endDate,
    $core.String? reason,
    $core.String? attachmentUrl,
  }) {
    final result = CreateLeaveRequestRequest._();
    if (employeeId != null) result.employeeId = employeeId;
    if (type != null) result.type = type;
    if (startDate != null) result.startDate = startDate;
    if (endDate != null) result.endDate = endDate;
    if (reason != null) result.reason = reason;
    if (attachmentUrl != null) result.attachmentUrl = attachmentUrl;
    return result;
  }

  CreateLeaveRequestRequest._();

  factory CreateLeaveRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLeaveRequestRequest()..mergeFromBuffer(data, registry);
  factory CreateLeaveRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLeaveRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateLeaveRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateLeaveRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'employeeId')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'startDate')
    ..aOS(4, _omitFieldNames ? '' : 'endDate')
    ..aOS(5, _omitFieldNames ? '' : 'reason')
    ..aOS(6, _omitFieldNames ? '' : 'attachmentUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLeaveRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLeaveRequestRequest copyWith(
          void Function(CreateLeaveRequestRequest) updates) =>
      super.copyWith((message) => updates(message as CreateLeaveRequestRequest))
          as CreateLeaveRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateLeaveRequestRequest() / CreateLeaveRequestRequest.new instead')
  static CreateLeaveRequestRequest create() => CreateLeaveRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateLeaveRequestRequest._();
  @$core.override
  CreateLeaveRequestRequest createEmptyInstance() =>
      CreateLeaveRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateLeaveRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateLeaveRequestRequest>(
          CreateLeaveRequestRequest.$_createMessage);
  static CreateLeaveRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get employeeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set employeeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployeeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployeeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get startDate => $_getSZ(2);
  @$pb.TagNumber(3)
  set startDate($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStartDate() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartDate() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get endDate => $_getSZ(3);
  @$pb.TagNumber(4)
  set endDate($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEndDate() => $_has(3);
  @$pb.TagNumber(4)
  void clearEndDate() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get reason => $_getSZ(4);
  @$pb.TagNumber(5)
  set reason($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasReason() => $_has(4);
  @$pb.TagNumber(5)
  void clearReason() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get attachmentUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set attachmentUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAttachmentUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearAttachmentUrl() => $_clearField(6);
}

class CreateLeaveRequestResponse extends $pb.GeneratedMessage {
  factory CreateLeaveRequestResponse({
    LeaveRequestItem? item,
  }) {
    final result = CreateLeaveRequestResponse._();
    if (item != null) result.item = item;
    return result;
  }

  CreateLeaveRequestResponse._();

  factory CreateLeaveRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLeaveRequestResponse()..mergeFromBuffer(data, registry);
  factory CreateLeaveRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLeaveRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateLeaveRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateLeaveRequestResponse.$_createMessage)
    ..aOM<LeaveRequestItem>(1, _omitFieldNames ? '' : 'item',
        subBuilder: LeaveRequestItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLeaveRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLeaveRequestResponse copyWith(
          void Function(CreateLeaveRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateLeaveRequestResponse))
          as CreateLeaveRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateLeaveRequestResponse() / CreateLeaveRequestResponse.new instead')
  static CreateLeaveRequestResponse create() => CreateLeaveRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateLeaveRequestResponse._();
  @$core.override
  CreateLeaveRequestResponse createEmptyInstance() =>
      CreateLeaveRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateLeaveRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateLeaveRequestResponse>(
          CreateLeaveRequestResponse.$_createMessage);
  static CreateLeaveRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  LeaveRequestItem get item => $_getN(0);
  @$pb.TagNumber(1)
  set item(LeaveRequestItem value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasItem() => $_has(0);
  @$pb.TagNumber(1)
  void clearItem() => $_clearField(1);
  @$pb.TagNumber(1)
  LeaveRequestItem ensureItem() => $_ensure(0);
}

class CancelLeaveRequestRequest extends $pb.GeneratedMessage {
  factory CancelLeaveRequestRequest({
    $core.String? id,
  }) {
    final result = CancelLeaveRequestRequest._();
    if (id != null) result.id = id;
    return result;
  }

  CancelLeaveRequestRequest._();

  factory CancelLeaveRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelLeaveRequestRequest()..mergeFromBuffer(data, registry);
  factory CancelLeaveRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelLeaveRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelLeaveRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CancelLeaveRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelLeaveRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelLeaveRequestRequest copyWith(
          void Function(CancelLeaveRequestRequest) updates) =>
      super.copyWith((message) => updates(message as CancelLeaveRequestRequest))
          as CancelLeaveRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelLeaveRequestRequest() / CancelLeaveRequestRequest.new instead')
  static CancelLeaveRequestRequest create() => CancelLeaveRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelLeaveRequestRequest._();
  @$core.override
  CancelLeaveRequestRequest createEmptyInstance() =>
      CancelLeaveRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelLeaveRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelLeaveRequestRequest>(
          CancelLeaveRequestRequest.$_createMessage);
  static CancelLeaveRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class CancelLeaveRequestResponse extends $pb.GeneratedMessage {
  factory CancelLeaveRequestResponse({
    LeaveRequestItem? item,
  }) {
    final result = CancelLeaveRequestResponse._();
    if (item != null) result.item = item;
    return result;
  }

  CancelLeaveRequestResponse._();

  factory CancelLeaveRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelLeaveRequestResponse()..mergeFromBuffer(data, registry);
  factory CancelLeaveRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelLeaveRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelLeaveRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CancelLeaveRequestResponse.$_createMessage)
    ..aOM<LeaveRequestItem>(1, _omitFieldNames ? '' : 'item',
        subBuilder: LeaveRequestItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelLeaveRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelLeaveRequestResponse copyWith(
          void Function(CancelLeaveRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CancelLeaveRequestResponse))
          as CancelLeaveRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelLeaveRequestResponse() / CancelLeaveRequestResponse.new instead')
  static CancelLeaveRequestResponse create() => CancelLeaveRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelLeaveRequestResponse._();
  @$core.override
  CancelLeaveRequestResponse createEmptyInstance() =>
      CancelLeaveRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelLeaveRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelLeaveRequestResponse>(
          CancelLeaveRequestResponse.$_createMessage);
  static CancelLeaveRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  LeaveRequestItem get item => $_getN(0);
  @$pb.TagNumber(1)
  set item(LeaveRequestItem value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasItem() => $_has(0);
  @$pb.TagNumber(1)
  void clearItem() => $_clearField(1);
  @$pb.TagNumber(1)
  LeaveRequestItem ensureItem() => $_ensure(0);
}

class ReviewLeaveRequestRequest extends $pb.GeneratedMessage {
  factory ReviewLeaveRequestRequest({
    $core.String? id,
    $core.String? note,
  }) {
    final result = ReviewLeaveRequestRequest._();
    if (id != null) result.id = id;
    if (note != null) result.note = note;
    return result;
  }

  ReviewLeaveRequestRequest._();

  factory ReviewLeaveRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewLeaveRequestRequest()..mergeFromBuffer(data, registry);
  factory ReviewLeaveRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewLeaveRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewLeaveRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReviewLeaveRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewLeaveRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewLeaveRequestRequest copyWith(
          void Function(ReviewLeaveRequestRequest) updates) =>
      super.copyWith((message) => updates(message as ReviewLeaveRequestRequest))
          as ReviewLeaveRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReviewLeaveRequestRequest() / ReviewLeaveRequestRequest.new instead')
  static ReviewLeaveRequestRequest create() => ReviewLeaveRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReviewLeaveRequestRequest._();
  @$core.override
  ReviewLeaveRequestRequest createEmptyInstance() =>
      ReviewLeaveRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static ReviewLeaveRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewLeaveRequestRequest>(
          ReviewLeaveRequestRequest.$_createMessage);
  static ReviewLeaveRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get note => $_getSZ(1);
  @$pb.TagNumber(2)
  set note($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearNote() => $_clearField(2);
}

class ReviewLeaveRequestResponse extends $pb.GeneratedMessage {
  factory ReviewLeaveRequestResponse({
    LeaveRequestItem? item,
  }) {
    final result = ReviewLeaveRequestResponse._();
    if (item != null) result.item = item;
    return result;
  }

  ReviewLeaveRequestResponse._();

  factory ReviewLeaveRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewLeaveRequestResponse()..mergeFromBuffer(data, registry);
  factory ReviewLeaveRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewLeaveRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewLeaveRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReviewLeaveRequestResponse.$_createMessage)
    ..aOM<LeaveRequestItem>(1, _omitFieldNames ? '' : 'item',
        subBuilder: LeaveRequestItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewLeaveRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewLeaveRequestResponse copyWith(
          void Function(ReviewLeaveRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ReviewLeaveRequestResponse))
          as ReviewLeaveRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReviewLeaveRequestResponse() / ReviewLeaveRequestResponse.new instead')
  static ReviewLeaveRequestResponse create() => ReviewLeaveRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReviewLeaveRequestResponse._();
  @$core.override
  ReviewLeaveRequestResponse createEmptyInstance() =>
      ReviewLeaveRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static ReviewLeaveRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewLeaveRequestResponse>(
          ReviewLeaveRequestResponse.$_createMessage);
  static ReviewLeaveRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  LeaveRequestItem get item => $_getN(0);
  @$pb.TagNumber(1)
  set item(LeaveRequestItem value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasItem() => $_has(0);
  @$pb.TagNumber(1)
  void clearItem() => $_clearField(1);
  @$pb.TagNumber(1)
  LeaveRequestItem ensureItem() => $_ensure(0);
}

class LeaveSummaryRow extends $pb.GeneratedMessage {
  factory LeaveSummaryRow({
    $core.String? employeeId,
    $core.String? employeeName,
    $core.int? cutiDays,
    $core.int? izinDays,
    $core.int? sakitDays,
    $core.int? totalDays,
  }) {
    final result = LeaveSummaryRow._();
    if (employeeId != null) result.employeeId = employeeId;
    if (employeeName != null) result.employeeName = employeeName;
    if (cutiDays != null) result.cutiDays = cutiDays;
    if (izinDays != null) result.izinDays = izinDays;
    if (sakitDays != null) result.sakitDays = sakitDays;
    if (totalDays != null) result.totalDays = totalDays;
    return result;
  }

  LeaveSummaryRow._();

  factory LeaveSummaryRow.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveSummaryRow()..mergeFromBuffer(data, registry);
  factory LeaveSummaryRow.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveSummaryRow()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveSummaryRow',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: LeaveSummaryRow.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'employeeId')
    ..aOS(2, _omitFieldNames ? '' : 'employeeName')
    ..aI(3, _omitFieldNames ? '' : 'cutiDays')
    ..aI(4, _omitFieldNames ? '' : 'izinDays')
    ..aI(5, _omitFieldNames ? '' : 'sakitDays')
    ..aI(6, _omitFieldNames ? '' : 'totalDays')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveSummaryRow clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveSummaryRow copyWith(void Function(LeaveSummaryRow) updates) =>
      super.copyWith((message) => updates(message as LeaveSummaryRow))
          as LeaveSummaryRow;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LeaveSummaryRow() / LeaveSummaryRow.new instead')
  static LeaveSummaryRow create() => LeaveSummaryRow._();
  static $pb.GeneratedMessage $_createMessage() => LeaveSummaryRow._();
  @$core.override
  LeaveSummaryRow createEmptyInstance() => LeaveSummaryRow._();
  @$core.pragma('dart2js:noInline')
  static LeaveSummaryRow getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LeaveSummaryRow>(
          LeaveSummaryRow.$_createMessage);
  static LeaveSummaryRow? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get employeeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set employeeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployeeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployeeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get employeeName => $_getSZ(1);
  @$pb.TagNumber(2)
  set employeeName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmployeeName() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmployeeName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get cutiDays => $_getIZ(2);
  @$pb.TagNumber(3)
  set cutiDays($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCutiDays() => $_has(2);
  @$pb.TagNumber(3)
  void clearCutiDays() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get izinDays => $_getIZ(3);
  @$pb.TagNumber(4)
  set izinDays($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIzinDays() => $_has(3);
  @$pb.TagNumber(4)
  void clearIzinDays() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get sakitDays => $_getIZ(4);
  @$pb.TagNumber(5)
  set sakitDays($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSakitDays() => $_has(4);
  @$pb.TagNumber(5)
  void clearSakitDays() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get totalDays => $_getIZ(5);
  @$pb.TagNumber(6)
  set totalDays($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTotalDays() => $_has(5);
  @$pb.TagNumber(6)
  void clearTotalDays() => $_clearField(6);
}

class GetLeaveSummaryRequest extends $pb.GeneratedMessage {
  factory GetLeaveSummaryRequest({
    $core.int? year,
    $core.int? month,
  }) {
    final result = GetLeaveSummaryRequest._();
    if (year != null) result.year = year;
    if (month != null) result.month = month;
    return result;
  }

  GetLeaveSummaryRequest._();

  factory GetLeaveSummaryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLeaveSummaryRequest()..mergeFromBuffer(data, registry);
  factory GetLeaveSummaryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLeaveSummaryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetLeaveSummaryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetLeaveSummaryRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'year')
    ..aI(2, _omitFieldNames ? '' : 'month')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLeaveSummaryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLeaveSummaryRequest copyWith(
          void Function(GetLeaveSummaryRequest) updates) =>
      super.copyWith((message) => updates(message as GetLeaveSummaryRequest))
          as GetLeaveSummaryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetLeaveSummaryRequest() / GetLeaveSummaryRequest.new instead')
  static GetLeaveSummaryRequest create() => GetLeaveSummaryRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetLeaveSummaryRequest._();
  @$core.override
  GetLeaveSummaryRequest createEmptyInstance() => GetLeaveSummaryRequest._();
  @$core.pragma('dart2js:noInline')
  static GetLeaveSummaryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetLeaveSummaryRequest>(
          GetLeaveSummaryRequest.$_createMessage);
  static GetLeaveSummaryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get year => $_getIZ(0);
  @$pb.TagNumber(1)
  set year($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasYear() => $_has(0);
  @$pb.TagNumber(1)
  void clearYear() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get month => $_getIZ(1);
  @$pb.TagNumber(2)
  set month($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMonth() => $_has(1);
  @$pb.TagNumber(2)
  void clearMonth() => $_clearField(2);
}

class GetLeaveSummaryResponse extends $pb.GeneratedMessage {
  factory GetLeaveSummaryResponse({
    $core.Iterable<LeaveSummaryRow>? rows,
  }) {
    final result = GetLeaveSummaryResponse._();
    if (rows != null) result.rows.addAll(rows);
    return result;
  }

  GetLeaveSummaryResponse._();

  factory GetLeaveSummaryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLeaveSummaryResponse()..mergeFromBuffer(data, registry);
  factory GetLeaveSummaryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetLeaveSummaryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetLeaveSummaryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetLeaveSummaryResponse.$_createMessage)
    ..pPM<LeaveSummaryRow>(1, _omitFieldNames ? '' : 'rows',
        subBuilder: LeaveSummaryRow.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLeaveSummaryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetLeaveSummaryResponse copyWith(
          void Function(GetLeaveSummaryResponse) updates) =>
      super.copyWith((message) => updates(message as GetLeaveSummaryResponse))
          as GetLeaveSummaryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetLeaveSummaryResponse() / GetLeaveSummaryResponse.new instead')
  static GetLeaveSummaryResponse create() => GetLeaveSummaryResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetLeaveSummaryResponse._();
  @$core.override
  GetLeaveSummaryResponse createEmptyInstance() => GetLeaveSummaryResponse._();
  @$core.pragma('dart2js:noInline')
  static GetLeaveSummaryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetLeaveSummaryResponse>(
          GetLeaveSummaryResponse.$_createMessage);
  static GetLeaveSummaryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<LeaveSummaryRow> get rows => $_getList(0);
}

class ShiftSwapRequestItem extends $pb.GeneratedMessage {
  factory ShiftSwapRequestItem({
    $core.String? id,
    $core.String? requesterId,
    $core.String? requesterName,
    $core.String? targetId,
    $core.String? targetName,
    $core.String? date,
    $core.String? requesterScheduleId,
    $core.String? targetScheduleId,
    $core.String? requesterShiftName,
    $core.String? requesterShiftColor,
    $core.String? targetShiftName,
    $core.String? targetShiftColor,
    $core.String? reason,
    $core.String? status,
    $core.String? reviewNote,
    $core.String? createdAt,
  }) {
    final result = ShiftSwapRequestItem._();
    if (id != null) result.id = id;
    if (requesterId != null) result.requesterId = requesterId;
    if (requesterName != null) result.requesterName = requesterName;
    if (targetId != null) result.targetId = targetId;
    if (targetName != null) result.targetName = targetName;
    if (date != null) result.date = date;
    if (requesterScheduleId != null)
      result.requesterScheduleId = requesterScheduleId;
    if (targetScheduleId != null) result.targetScheduleId = targetScheduleId;
    if (requesterShiftName != null)
      result.requesterShiftName = requesterShiftName;
    if (requesterShiftColor != null)
      result.requesterShiftColor = requesterShiftColor;
    if (targetShiftName != null) result.targetShiftName = targetShiftName;
    if (targetShiftColor != null) result.targetShiftColor = targetShiftColor;
    if (reason != null) result.reason = reason;
    if (status != null) result.status = status;
    if (reviewNote != null) result.reviewNote = reviewNote;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  ShiftSwapRequestItem._();

  factory ShiftSwapRequestItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSwapRequestItem()..mergeFromBuffer(data, registry);
  factory ShiftSwapRequestItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSwapRequestItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShiftSwapRequestItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ShiftSwapRequestItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'requesterId')
    ..aOS(3, _omitFieldNames ? '' : 'requesterName')
    ..aOS(4, _omitFieldNames ? '' : 'targetId')
    ..aOS(5, _omitFieldNames ? '' : 'targetName')
    ..aOS(6, _omitFieldNames ? '' : 'date')
    ..aOS(7, _omitFieldNames ? '' : 'requesterScheduleId')
    ..aOS(8, _omitFieldNames ? '' : 'targetScheduleId')
    ..aOS(9, _omitFieldNames ? '' : 'requesterShiftName')
    ..aOS(10, _omitFieldNames ? '' : 'requesterShiftColor')
    ..aOS(11, _omitFieldNames ? '' : 'targetShiftName')
    ..aOS(12, _omitFieldNames ? '' : 'targetShiftColor')
    ..aOS(13, _omitFieldNames ? '' : 'reason')
    ..aOS(14, _omitFieldNames ? '' : 'status')
    ..aOS(15, _omitFieldNames ? '' : 'reviewNote')
    ..aOS(16, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSwapRequestItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSwapRequestItem copyWith(void Function(ShiftSwapRequestItem) updates) =>
      super.copyWith((message) => updates(message as ShiftSwapRequestItem))
          as ShiftSwapRequestItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ShiftSwapRequestItem() / ShiftSwapRequestItem.new instead')
  static ShiftSwapRequestItem create() => ShiftSwapRequestItem._();
  static $pb.GeneratedMessage $_createMessage() => ShiftSwapRequestItem._();
  @$core.override
  ShiftSwapRequestItem createEmptyInstance() => ShiftSwapRequestItem._();
  @$core.pragma('dart2js:noInline')
  static ShiftSwapRequestItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShiftSwapRequestItem>(
          ShiftSwapRequestItem.$_createMessage);
  static ShiftSwapRequestItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get requesterId => $_getSZ(1);
  @$pb.TagNumber(2)
  set requesterId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRequesterId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRequesterId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get requesterName => $_getSZ(2);
  @$pb.TagNumber(3)
  set requesterName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRequesterName() => $_has(2);
  @$pb.TagNumber(3)
  void clearRequesterName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get targetId => $_getSZ(3);
  @$pb.TagNumber(4)
  set targetId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTargetId() => $_has(3);
  @$pb.TagNumber(4)
  void clearTargetId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get targetName => $_getSZ(4);
  @$pb.TagNumber(5)
  set targetName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTargetName() => $_has(4);
  @$pb.TagNumber(5)
  void clearTargetName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get date => $_getSZ(5);
  @$pb.TagNumber(6)
  set date($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDate() => $_has(5);
  @$pb.TagNumber(6)
  void clearDate() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get requesterScheduleId => $_getSZ(6);
  @$pb.TagNumber(7)
  set requesterScheduleId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRequesterScheduleId() => $_has(6);
  @$pb.TagNumber(7)
  void clearRequesterScheduleId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get targetScheduleId => $_getSZ(7);
  @$pb.TagNumber(8)
  set targetScheduleId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTargetScheduleId() => $_has(7);
  @$pb.TagNumber(8)
  void clearTargetScheduleId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get requesterShiftName => $_getSZ(8);
  @$pb.TagNumber(9)
  set requesterShiftName($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasRequesterShiftName() => $_has(8);
  @$pb.TagNumber(9)
  void clearRequesterShiftName() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get requesterShiftColor => $_getSZ(9);
  @$pb.TagNumber(10)
  set requesterShiftColor($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasRequesterShiftColor() => $_has(9);
  @$pb.TagNumber(10)
  void clearRequesterShiftColor() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get targetShiftName => $_getSZ(10);
  @$pb.TagNumber(11)
  set targetShiftName($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTargetShiftName() => $_has(10);
  @$pb.TagNumber(11)
  void clearTargetShiftName() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get targetShiftColor => $_getSZ(11);
  @$pb.TagNumber(12)
  set targetShiftColor($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTargetShiftColor() => $_has(11);
  @$pb.TagNumber(12)
  void clearTargetShiftColor() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get reason => $_getSZ(12);
  @$pb.TagNumber(13)
  set reason($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasReason() => $_has(12);
  @$pb.TagNumber(13)
  void clearReason() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get status => $_getSZ(13);
  @$pb.TagNumber(14)
  set status($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasStatus() => $_has(13);
  @$pb.TagNumber(14)
  void clearStatus() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get reviewNote => $_getSZ(14);
  @$pb.TagNumber(15)
  set reviewNote($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasReviewNote() => $_has(14);
  @$pb.TagNumber(15)
  void clearReviewNote() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get createdAt => $_getSZ(15);
  @$pb.TagNumber(16)
  set createdAt($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasCreatedAt() => $_has(15);
  @$pb.TagNumber(16)
  void clearCreatedAt() => $_clearField(16);
}

class ListShiftSwapRequestsRequest extends $pb.GeneratedMessage {
  factory ListShiftSwapRequestsRequest() => ListShiftSwapRequestsRequest._();

  ListShiftSwapRequestsRequest._();

  factory ListShiftSwapRequestsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftSwapRequestsRequest()..mergeFromBuffer(data, registry);
  factory ListShiftSwapRequestsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftSwapRequestsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListShiftSwapRequestsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListShiftSwapRequestsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftSwapRequestsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftSwapRequestsRequest copyWith(
          void Function(ListShiftSwapRequestsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListShiftSwapRequestsRequest))
          as ListShiftSwapRequestsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListShiftSwapRequestsRequest() / ListShiftSwapRequestsRequest.new instead')
  static ListShiftSwapRequestsRequest create() =>
      ListShiftSwapRequestsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListShiftSwapRequestsRequest._();
  @$core.override
  ListShiftSwapRequestsRequest createEmptyInstance() =>
      ListShiftSwapRequestsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListShiftSwapRequestsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListShiftSwapRequestsRequest>(
          ListShiftSwapRequestsRequest.$_createMessage);
  static ListShiftSwapRequestsRequest? _defaultInstance;
}

class ListShiftSwapRequestsResponse extends $pb.GeneratedMessage {
  factory ListShiftSwapRequestsResponse({
    $core.Iterable<ShiftSwapRequestItem>? items,
  }) {
    final result = ListShiftSwapRequestsResponse._();
    if (items != null) result.items.addAll(items);
    return result;
  }

  ListShiftSwapRequestsResponse._();

  factory ListShiftSwapRequestsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftSwapRequestsResponse()..mergeFromBuffer(data, registry);
  factory ListShiftSwapRequestsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftSwapRequestsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListShiftSwapRequestsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListShiftSwapRequestsResponse.$_createMessage)
    ..pPM<ShiftSwapRequestItem>(1, _omitFieldNames ? '' : 'items',
        subBuilder: ShiftSwapRequestItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftSwapRequestsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftSwapRequestsResponse copyWith(
          void Function(ListShiftSwapRequestsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListShiftSwapRequestsResponse))
          as ListShiftSwapRequestsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListShiftSwapRequestsResponse() / ListShiftSwapRequestsResponse.new instead')
  static ListShiftSwapRequestsResponse create() =>
      ListShiftSwapRequestsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListShiftSwapRequestsResponse._();
  @$core.override
  ListShiftSwapRequestsResponse createEmptyInstance() =>
      ListShiftSwapRequestsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListShiftSwapRequestsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListShiftSwapRequestsResponse>(
          ListShiftSwapRequestsResponse.$_createMessage);
  static ListShiftSwapRequestsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ShiftSwapRequestItem> get items => $_getList(0);
}

class CreateShiftSwapRequestRequest extends $pb.GeneratedMessage {
  factory CreateShiftSwapRequestRequest({
    $core.String? targetId,
    $core.String? date,
    $core.String? reason,
  }) {
    final result = CreateShiftSwapRequestRequest._();
    if (targetId != null) result.targetId = targetId;
    if (date != null) result.date = date;
    if (reason != null) result.reason = reason;
    return result;
  }

  CreateShiftSwapRequestRequest._();

  factory CreateShiftSwapRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateShiftSwapRequestRequest()..mergeFromBuffer(data, registry);
  factory CreateShiftSwapRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateShiftSwapRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateShiftSwapRequestRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateShiftSwapRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'targetId')
    ..aOS(2, _omitFieldNames ? '' : 'date')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateShiftSwapRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateShiftSwapRequestRequest copyWith(
          void Function(CreateShiftSwapRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateShiftSwapRequestRequest))
          as CreateShiftSwapRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateShiftSwapRequestRequest() / CreateShiftSwapRequestRequest.new instead')
  static CreateShiftSwapRequestRequest create() =>
      CreateShiftSwapRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateShiftSwapRequestRequest._();
  @$core.override
  CreateShiftSwapRequestRequest createEmptyInstance() =>
      CreateShiftSwapRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateShiftSwapRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateShiftSwapRequestRequest>(
          CreateShiftSwapRequestRequest.$_createMessage);
  static CreateShiftSwapRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get targetId => $_getSZ(0);
  @$pb.TagNumber(1)
  set targetId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTargetId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTargetId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get date => $_getSZ(1);
  @$pb.TagNumber(2)
  set date($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class CreateShiftSwapRequestResponse extends $pb.GeneratedMessage {
  factory CreateShiftSwapRequestResponse({
    ShiftSwapRequestItem? item,
  }) {
    final result = CreateShiftSwapRequestResponse._();
    if (item != null) result.item = item;
    return result;
  }

  CreateShiftSwapRequestResponse._();

  factory CreateShiftSwapRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateShiftSwapRequestResponse()..mergeFromBuffer(data, registry);
  factory CreateShiftSwapRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateShiftSwapRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateShiftSwapRequestResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateShiftSwapRequestResponse.$_createMessage)
    ..aOM<ShiftSwapRequestItem>(1, _omitFieldNames ? '' : 'item',
        subBuilder: ShiftSwapRequestItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateShiftSwapRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateShiftSwapRequestResponse copyWith(
          void Function(CreateShiftSwapRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateShiftSwapRequestResponse))
          as CreateShiftSwapRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateShiftSwapRequestResponse() / CreateShiftSwapRequestResponse.new instead')
  static CreateShiftSwapRequestResponse create() =>
      CreateShiftSwapRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateShiftSwapRequestResponse._();
  @$core.override
  CreateShiftSwapRequestResponse createEmptyInstance() =>
      CreateShiftSwapRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateShiftSwapRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateShiftSwapRequestResponse>(
          CreateShiftSwapRequestResponse.$_createMessage);
  static CreateShiftSwapRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ShiftSwapRequestItem get item => $_getN(0);
  @$pb.TagNumber(1)
  set item(ShiftSwapRequestItem value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasItem() => $_has(0);
  @$pb.TagNumber(1)
  void clearItem() => $_clearField(1);
  @$pb.TagNumber(1)
  ShiftSwapRequestItem ensureItem() => $_ensure(0);
}

class ShiftSwapActionRequest extends $pb.GeneratedMessage {
  factory ShiftSwapActionRequest({
    $core.String? id,
    $core.String? note,
  }) {
    final result = ShiftSwapActionRequest._();
    if (id != null) result.id = id;
    if (note != null) result.note = note;
    return result;
  }

  ShiftSwapActionRequest._();

  factory ShiftSwapActionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSwapActionRequest()..mergeFromBuffer(data, registry);
  factory ShiftSwapActionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSwapActionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShiftSwapActionRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ShiftSwapActionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSwapActionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSwapActionRequest copyWith(
          void Function(ShiftSwapActionRequest) updates) =>
      super.copyWith((message) => updates(message as ShiftSwapActionRequest))
          as ShiftSwapActionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ShiftSwapActionRequest() / ShiftSwapActionRequest.new instead')
  static ShiftSwapActionRequest create() => ShiftSwapActionRequest._();
  static $pb.GeneratedMessage $_createMessage() => ShiftSwapActionRequest._();
  @$core.override
  ShiftSwapActionRequest createEmptyInstance() => ShiftSwapActionRequest._();
  @$core.pragma('dart2js:noInline')
  static ShiftSwapActionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShiftSwapActionRequest>(
          ShiftSwapActionRequest.$_createMessage);
  static ShiftSwapActionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get note => $_getSZ(1);
  @$pb.TagNumber(2)
  set note($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearNote() => $_clearField(2);
}

class ShiftSwapActionResponse extends $pb.GeneratedMessage {
  factory ShiftSwapActionResponse({
    ShiftSwapRequestItem? item,
  }) {
    final result = ShiftSwapActionResponse._();
    if (item != null) result.item = item;
    return result;
  }

  ShiftSwapActionResponse._();

  factory ShiftSwapActionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSwapActionResponse()..mergeFromBuffer(data, registry);
  factory ShiftSwapActionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSwapActionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShiftSwapActionResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ShiftSwapActionResponse.$_createMessage)
    ..aOM<ShiftSwapRequestItem>(1, _omitFieldNames ? '' : 'item',
        subBuilder: ShiftSwapRequestItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSwapActionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSwapActionResponse copyWith(
          void Function(ShiftSwapActionResponse) updates) =>
      super.copyWith((message) => updates(message as ShiftSwapActionResponse))
          as ShiftSwapActionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ShiftSwapActionResponse() / ShiftSwapActionResponse.new instead')
  static ShiftSwapActionResponse create() => ShiftSwapActionResponse._();
  static $pb.GeneratedMessage $_createMessage() => ShiftSwapActionResponse._();
  @$core.override
  ShiftSwapActionResponse createEmptyInstance() => ShiftSwapActionResponse._();
  @$core.pragma('dart2js:noInline')
  static ShiftSwapActionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShiftSwapActionResponse>(
          ShiftSwapActionResponse.$_createMessage);
  static ShiftSwapActionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ShiftSwapRequestItem get item => $_getN(0);
  @$pb.TagNumber(1)
  set item(ShiftSwapRequestItem value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasItem() => $_has(0);
  @$pb.TagNumber(1)
  void clearItem() => $_clearField(1);
  @$pb.TagNumber(1)
  ShiftSwapRequestItem ensureItem() => $_ensure(0);
}

class DirectSwapShiftsRequest extends $pb.GeneratedMessage {
  factory DirectSwapShiftsRequest({
    $core.String? requesterId,
    $core.String? targetId,
    $core.String? date,
    $core.String? reason,
  }) {
    final result = DirectSwapShiftsRequest._();
    if (requesterId != null) result.requesterId = requesterId;
    if (targetId != null) result.targetId = targetId;
    if (date != null) result.date = date;
    if (reason != null) result.reason = reason;
    return result;
  }

  DirectSwapShiftsRequest._();

  factory DirectSwapShiftsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectSwapShiftsRequest()..mergeFromBuffer(data, registry);
  factory DirectSwapShiftsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectSwapShiftsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DirectSwapShiftsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DirectSwapShiftsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requesterId')
    ..aOS(2, _omitFieldNames ? '' : 'targetId')
    ..aOS(3, _omitFieldNames ? '' : 'date')
    ..aOS(4, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectSwapShiftsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectSwapShiftsRequest copyWith(
          void Function(DirectSwapShiftsRequest) updates) =>
      super.copyWith((message) => updates(message as DirectSwapShiftsRequest))
          as DirectSwapShiftsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DirectSwapShiftsRequest() / DirectSwapShiftsRequest.new instead')
  static DirectSwapShiftsRequest create() => DirectSwapShiftsRequest._();
  static $pb.GeneratedMessage $_createMessage() => DirectSwapShiftsRequest._();
  @$core.override
  DirectSwapShiftsRequest createEmptyInstance() => DirectSwapShiftsRequest._();
  @$core.pragma('dart2js:noInline')
  static DirectSwapShiftsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DirectSwapShiftsRequest>(
          DirectSwapShiftsRequest.$_createMessage);
  static DirectSwapShiftsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requesterId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requesterId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequesterId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequesterId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get targetId => $_getSZ(1);
  @$pb.TagNumber(2)
  set targetId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get date => $_getSZ(2);
  @$pb.TagNumber(3)
  set date($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDate() => $_has(2);
  @$pb.TagNumber(3)
  void clearDate() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get reason => $_getSZ(3);
  @$pb.TagNumber(4)
  set reason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearReason() => $_clearField(4);
}

class DirectSwapShiftsResponse extends $pb.GeneratedMessage {
  factory DirectSwapShiftsResponse({
    $core.Iterable<WorkScheduleEntry>? schedules,
  }) {
    final result = DirectSwapShiftsResponse._();
    if (schedules != null) result.schedules.addAll(schedules);
    return result;
  }

  DirectSwapShiftsResponse._();

  factory DirectSwapShiftsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectSwapShiftsResponse()..mergeFromBuffer(data, registry);
  factory DirectSwapShiftsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DirectSwapShiftsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DirectSwapShiftsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DirectSwapShiftsResponse.$_createMessage)
    ..pPM<WorkScheduleEntry>(1, _omitFieldNames ? '' : 'schedules',
        subBuilder: WorkScheduleEntry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectSwapShiftsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DirectSwapShiftsResponse copyWith(
          void Function(DirectSwapShiftsResponse) updates) =>
      super.copyWith((message) => updates(message as DirectSwapShiftsResponse))
          as DirectSwapShiftsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DirectSwapShiftsResponse() / DirectSwapShiftsResponse.new instead')
  static DirectSwapShiftsResponse create() => DirectSwapShiftsResponse._();
  static $pb.GeneratedMessage $_createMessage() => DirectSwapShiftsResponse._();
  @$core.override
  DirectSwapShiftsResponse createEmptyInstance() =>
      DirectSwapShiftsResponse._();
  @$core.pragma('dart2js:noInline')
  static DirectSwapShiftsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DirectSwapShiftsResponse>(
          DirectSwapShiftsResponse.$_createMessage);
  static DirectSwapShiftsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<WorkScheduleEntry> get schedules => $_getList(0);
}

class WorkScheduleServiceApi {
  final $pb.RpcClient _client;

  WorkScheduleServiceApi(this._client);

  $async.Future<GetWorkScheduleSettingsResponse> getWorkScheduleSettings(
          $pb.ClientContext? ctx, GetWorkScheduleSettingsRequest request) =>
      _client.invoke<GetWorkScheduleSettingsResponse>(
          ctx,
          'WorkScheduleService',
          'GetWorkScheduleSettings',
          request,
          GetWorkScheduleSettingsResponse());
  $async.Future<UpdateWorkScheduleSettingsResponse> updateWorkScheduleSettings(
          $pb.ClientContext? ctx, UpdateWorkScheduleSettingsRequest request) =>
      _client.invoke<UpdateWorkScheduleSettingsResponse>(
          ctx,
          'WorkScheduleService',
          'UpdateWorkScheduleSettings',
          request,
          UpdateWorkScheduleSettingsResponse());
  $async.Future<ListWorkShiftTemplatesResponse> listWorkShiftTemplates(
          $pb.ClientContext? ctx, ListWorkShiftTemplatesRequest request) =>
      _client.invoke<ListWorkShiftTemplatesResponse>(ctx, 'WorkScheduleService',
          'ListWorkShiftTemplates', request, ListWorkShiftTemplatesResponse());
  $async.Future<CreateWorkShiftTemplateResponse> createWorkShiftTemplate(
          $pb.ClientContext? ctx, CreateWorkShiftTemplateRequest request) =>
      _client.invoke<CreateWorkShiftTemplateResponse>(
          ctx,
          'WorkScheduleService',
          'CreateWorkShiftTemplate',
          request,
          CreateWorkShiftTemplateResponse());
  $async.Future<UpdateWorkShiftTemplateResponse> updateWorkShiftTemplate(
          $pb.ClientContext? ctx, UpdateWorkShiftTemplateRequest request) =>
      _client.invoke<UpdateWorkShiftTemplateResponse>(
          ctx,
          'WorkScheduleService',
          'UpdateWorkShiftTemplate',
          request,
          UpdateWorkShiftTemplateResponse());
  $async.Future<ListWorkSchedulesResponse> listWorkSchedules(
          $pb.ClientContext? ctx, ListWorkSchedulesRequest request) =>
      _client.invoke<ListWorkSchedulesResponse>(ctx, 'WorkScheduleService',
          'ListWorkSchedules', request, ListWorkSchedulesResponse());
  $async.Future<UpsertWorkSchedulesResponse> upsertWorkSchedules(
          $pb.ClientContext? ctx, UpsertWorkSchedulesRequest request) =>
      _client.invoke<UpsertWorkSchedulesResponse>(ctx, 'WorkScheduleService',
          'UpsertWorkSchedules', request, UpsertWorkSchedulesResponse());
  $async.Future<CopyLastWeekSchedulesResponse> copyLastWeekSchedules(
          $pb.ClientContext? ctx, CopyLastWeekSchedulesRequest request) =>
      _client.invoke<CopyLastWeekSchedulesResponse>(ctx, 'WorkScheduleService',
          'CopyLastWeekSchedules', request, CopyLastWeekSchedulesResponse());
  $async.Future<ListWorkHolidaysResponse> listWorkHolidays(
          $pb.ClientContext? ctx, ListWorkHolidaysRequest request) =>
      _client.invoke<ListWorkHolidaysResponse>(ctx, 'WorkScheduleService',
          'ListWorkHolidays', request, ListWorkHolidaysResponse());
  $async.Future<CreateWorkHolidayResponse> createWorkHoliday(
          $pb.ClientContext? ctx, CreateWorkHolidayRequest request) =>
      _client.invoke<CreateWorkHolidayResponse>(ctx, 'WorkScheduleService',
          'CreateWorkHoliday', request, CreateWorkHolidayResponse());
  $async.Future<UpdateWorkHolidayResponse> updateWorkHoliday(
          $pb.ClientContext? ctx, UpdateWorkHolidayRequest request) =>
      _client.invoke<UpdateWorkHolidayResponse>(ctx, 'WorkScheduleService',
          'UpdateWorkHoliday', request, UpdateWorkHolidayResponse());
  $async.Future<DeleteWorkHolidayResponse> deleteWorkHoliday(
          $pb.ClientContext? ctx, DeleteWorkHolidayRequest request) =>
      _client.invoke<DeleteWorkHolidayResponse>(ctx, 'WorkScheduleService',
          'DeleteWorkHoliday', request, DeleteWorkHolidayResponse());
  $async.Future<ListLeaveRequestsResponse> listLeaveRequests(
          $pb.ClientContext? ctx, ListLeaveRequestsRequest request) =>
      _client.invoke<ListLeaveRequestsResponse>(ctx, 'WorkScheduleService',
          'ListLeaveRequests', request, ListLeaveRequestsResponse());
  $async.Future<CreateLeaveRequestResponse> createLeaveRequest(
          $pb.ClientContext? ctx, CreateLeaveRequestRequest request) =>
      _client.invoke<CreateLeaveRequestResponse>(ctx, 'WorkScheduleService',
          'CreateLeaveRequest', request, CreateLeaveRequestResponse());
  $async.Future<CancelLeaveRequestResponse> cancelLeaveRequest(
          $pb.ClientContext? ctx, CancelLeaveRequestRequest request) =>
      _client.invoke<CancelLeaveRequestResponse>(ctx, 'WorkScheduleService',
          'CancelLeaveRequest', request, CancelLeaveRequestResponse());
  $async.Future<ReviewLeaveRequestResponse> approveLeaveRequest(
          $pb.ClientContext? ctx, ReviewLeaveRequestRequest request) =>
      _client.invoke<ReviewLeaveRequestResponse>(ctx, 'WorkScheduleService',
          'ApproveLeaveRequest', request, ReviewLeaveRequestResponse());
  $async.Future<ReviewLeaveRequestResponse> rejectLeaveRequest(
          $pb.ClientContext? ctx, ReviewLeaveRequestRequest request) =>
      _client.invoke<ReviewLeaveRequestResponse>(ctx, 'WorkScheduleService',
          'RejectLeaveRequest', request, ReviewLeaveRequestResponse());
  $async.Future<GetLeaveSummaryResponse> getLeaveSummary(
          $pb.ClientContext? ctx, GetLeaveSummaryRequest request) =>
      _client.invoke<GetLeaveSummaryResponse>(ctx, 'WorkScheduleService',
          'GetLeaveSummary', request, GetLeaveSummaryResponse());
  $async.Future<ListShiftSwapRequestsResponse> listShiftSwapRequests(
          $pb.ClientContext? ctx, ListShiftSwapRequestsRequest request) =>
      _client.invoke<ListShiftSwapRequestsResponse>(ctx, 'WorkScheduleService',
          'ListShiftSwapRequests', request, ListShiftSwapRequestsResponse());
  $async.Future<CreateShiftSwapRequestResponse> createShiftSwapRequest(
          $pb.ClientContext? ctx, CreateShiftSwapRequestRequest request) =>
      _client.invoke<CreateShiftSwapRequestResponse>(ctx, 'WorkScheduleService',
          'CreateShiftSwapRequest', request, CreateShiftSwapRequestResponse());
  $async.Future<ShiftSwapActionResponse> acceptShiftSwapRequest(
          $pb.ClientContext? ctx, ShiftSwapActionRequest request) =>
      _client.invoke<ShiftSwapActionResponse>(ctx, 'WorkScheduleService',
          'AcceptShiftSwapRequest', request, ShiftSwapActionResponse());
  $async.Future<ShiftSwapActionResponse> declineShiftSwapRequest(
          $pb.ClientContext? ctx, ShiftSwapActionRequest request) =>
      _client.invoke<ShiftSwapActionResponse>(ctx, 'WorkScheduleService',
          'DeclineShiftSwapRequest', request, ShiftSwapActionResponse());
  $async.Future<ShiftSwapActionResponse> approveShiftSwapRequest(
          $pb.ClientContext? ctx, ShiftSwapActionRequest request) =>
      _client.invoke<ShiftSwapActionResponse>(ctx, 'WorkScheduleService',
          'ApproveShiftSwapRequest', request, ShiftSwapActionResponse());
  $async.Future<ShiftSwapActionResponse> rejectShiftSwapRequest(
          $pb.ClientContext? ctx, ShiftSwapActionRequest request) =>
      _client.invoke<ShiftSwapActionResponse>(ctx, 'WorkScheduleService',
          'RejectShiftSwapRequest', request, ShiftSwapActionResponse());
  $async.Future<ShiftSwapActionResponse> cancelShiftSwapRequest(
          $pb.ClientContext? ctx, ShiftSwapActionRequest request) =>
      _client.invoke<ShiftSwapActionResponse>(ctx, 'WorkScheduleService',
          'CancelShiftSwapRequest', request, ShiftSwapActionResponse());
  $async.Future<DirectSwapShiftsResponse> directSwapShifts(
          $pb.ClientContext? ctx, DirectSwapShiftsRequest request) =>
      _client.invoke<DirectSwapShiftsResponse>(ctx, 'WorkScheduleService',
          'DirectSwapShifts', request, DirectSwapShiftsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
