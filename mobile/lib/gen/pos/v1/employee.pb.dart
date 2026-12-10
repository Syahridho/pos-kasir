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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Employee extends $pb.GeneratedMessage {
  factory Employee({
    $core.String? id,
    $core.String? name,
    $core.String? email,
    $core.String? phone,
    $core.String? role,
    $core.bool? isActive,
    $core.String? status,
    $core.String? avatarUrl,
    $core.String? createdAt,
  }) {
    final result = Employee._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (email != null) result.email = email;
    if (phone != null) result.phone = phone;
    if (role != null) result.role = role;
    if (isActive != null) result.isActive = isActive;
    if (status != null) result.status = status;
    if (avatarUrl != null) result.avatarUrl = avatarUrl;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  Employee._();

  factory Employee.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Employee()..mergeFromBuffer(data, registry);
  factory Employee.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Employee()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Employee',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: Employee.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'email')
    ..aOS(4, _omitFieldNames ? '' : 'phone')
    ..aOS(5, _omitFieldNames ? '' : 'role')
    ..aOB(6, _omitFieldNames ? '' : 'isActive')
    ..aOS(7, _omitFieldNames ? '' : 'status')
    ..aOS(8, _omitFieldNames ? '' : 'avatarUrl')
    ..aOS(9, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Employee clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Employee copyWith(void Function(Employee) updates) =>
      super.copyWith((message) => updates(message as Employee)) as Employee;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Employee() / Employee.new instead')
  static Employee create() => Employee._();
  static $pb.GeneratedMessage $_createMessage() => Employee._();
  @$core.override
  Employee createEmptyInstance() => Employee._();
  @$core.pragma('dart2js:noInline')
  static Employee getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Employee>(Employee.$_createMessage);
  static Employee? _defaultInstance;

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
  $core.String get email => $_getSZ(2);
  @$pb.TagNumber(3)
  set email($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmail() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get phone => $_getSZ(3);
  @$pb.TagNumber(4)
  set phone($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPhone() => $_has(3);
  @$pb.TagNumber(4)
  void clearPhone() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get role => $_getSZ(4);
  @$pb.TagNumber(5)
  set role($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRole() => $_has(4);
  @$pb.TagNumber(5)
  void clearRole() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isActive => $_getBF(5);
  @$pb.TagNumber(6)
  set isActive($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsActive() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsActive() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get status => $_getSZ(6);
  @$pb.TagNumber(7)
  set status($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearStatus() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get avatarUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set avatarUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasAvatarUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearAvatarUrl() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get createdAt => $_getSZ(8);
  @$pb.TagNumber(9)
  set createdAt($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCreatedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearCreatedAt() => $_clearField(9);
}

class GetMeRequest extends $pb.GeneratedMessage {
  factory GetMeRequest() => GetMeRequest._();

  GetMeRequest._();

  factory GetMeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMeRequest()..mergeFromBuffer(data, registry);
  factory GetMeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetMeRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeRequest copyWith(void Function(GetMeRequest) updates) =>
      super.copyWith((message) => updates(message as GetMeRequest))
          as GetMeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetMeRequest() / GetMeRequest.new instead')
  static GetMeRequest create() => GetMeRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetMeRequest._();
  @$core.override
  GetMeRequest createEmptyInstance() => GetMeRequest._();
  @$core.pragma('dart2js:noInline')
  static GetMeRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetMeRequest>(
          GetMeRequest.$_createMessage);
  static GetMeRequest? _defaultInstance;
}

class GetMeResponse extends $pb.GeneratedMessage {
  factory GetMeResponse({
    Employee? employee,
  }) {
    final result = GetMeResponse._();
    if (employee != null) result.employee = employee;
    return result;
  }

  GetMeResponse._();

  factory GetMeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMeResponse()..mergeFromBuffer(data, registry);
  factory GetMeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetMeResponse.$_createMessage)
    ..aOM<Employee>(1, _omitFieldNames ? '' : 'employee',
        subBuilder: Employee.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeResponse copyWith(void Function(GetMeResponse) updates) =>
      super.copyWith((message) => updates(message as GetMeResponse))
          as GetMeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetMeResponse() / GetMeResponse.new instead')
  static GetMeResponse create() => GetMeResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetMeResponse._();
  @$core.override
  GetMeResponse createEmptyInstance() => GetMeResponse._();
  @$core.pragma('dart2js:noInline')
  static GetMeResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetMeResponse>(
          GetMeResponse.$_createMessage);
  static GetMeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Employee get employee => $_getN(0);
  @$pb.TagNumber(1)
  set employee(Employee value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployee() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployee() => $_clearField(1);
  @$pb.TagNumber(1)
  Employee ensureEmployee() => $_ensure(0);
}

class ListEmployeesRequest extends $pb.GeneratedMessage {
  factory ListEmployeesRequest() => ListEmployeesRequest._();

  ListEmployeesRequest._();

  factory ListEmployeesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEmployeesRequest()..mergeFromBuffer(data, registry);
  factory ListEmployeesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEmployeesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListEmployeesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListEmployeesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEmployeesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEmployeesRequest copyWith(void Function(ListEmployeesRequest) updates) =>
      super.copyWith((message) => updates(message as ListEmployeesRequest))
          as ListEmployeesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListEmployeesRequest() / ListEmployeesRequest.new instead')
  static ListEmployeesRequest create() => ListEmployeesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListEmployeesRequest._();
  @$core.override
  ListEmployeesRequest createEmptyInstance() => ListEmployeesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListEmployeesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListEmployeesRequest>(
          ListEmployeesRequest.$_createMessage);
  static ListEmployeesRequest? _defaultInstance;
}

class ListEmployeesResponse extends $pb.GeneratedMessage {
  factory ListEmployeesResponse({
    $core.Iterable<Employee>? employees,
  }) {
    final result = ListEmployeesResponse._();
    if (employees != null) result.employees.addAll(employees);
    return result;
  }

  ListEmployeesResponse._();

  factory ListEmployeesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEmployeesResponse()..mergeFromBuffer(data, registry);
  factory ListEmployeesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListEmployeesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListEmployeesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListEmployeesResponse.$_createMessage)
    ..pPM<Employee>(1, _omitFieldNames ? '' : 'employees',
        subBuilder: Employee.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEmployeesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListEmployeesResponse copyWith(
          void Function(ListEmployeesResponse) updates) =>
      super.copyWith((message) => updates(message as ListEmployeesResponse))
          as ListEmployeesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListEmployeesResponse() / ListEmployeesResponse.new instead')
  static ListEmployeesResponse create() => ListEmployeesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListEmployeesResponse._();
  @$core.override
  ListEmployeesResponse createEmptyInstance() => ListEmployeesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListEmployeesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListEmployeesResponse>(
          ListEmployeesResponse.$_createMessage);
  static ListEmployeesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Employee> get employees => $_getList(0);
}

class CreateEmployeeRequest extends $pb.GeneratedMessage {
  factory CreateEmployeeRequest({
    $core.String? name,
    $core.String? email,
    $core.String? phone,
    $core.String? role,
  }) {
    final result = CreateEmployeeRequest._();
    if (name != null) result.name = name;
    if (email != null) result.email = email;
    if (phone != null) result.phone = phone;
    if (role != null) result.role = role;
    return result;
  }

  CreateEmployeeRequest._();

  factory CreateEmployeeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEmployeeRequest()..mergeFromBuffer(data, registry);
  factory CreateEmployeeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEmployeeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateEmployeeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateEmployeeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..aOS(3, _omitFieldNames ? '' : 'phone')
    ..aOS(4, _omitFieldNames ? '' : 'role')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEmployeeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEmployeeRequest copyWith(
          void Function(CreateEmployeeRequest) updates) =>
      super.copyWith((message) => updates(message as CreateEmployeeRequest))
          as CreateEmployeeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateEmployeeRequest() / CreateEmployeeRequest.new instead')
  static CreateEmployeeRequest create() => CreateEmployeeRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateEmployeeRequest._();
  @$core.override
  CreateEmployeeRequest createEmptyInstance() => CreateEmployeeRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateEmployeeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateEmployeeRequest>(
          CreateEmployeeRequest.$_createMessage);
  static CreateEmployeeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get phone => $_getSZ(2);
  @$pb.TagNumber(3)
  set phone($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPhone() => $_has(2);
  @$pb.TagNumber(3)
  void clearPhone() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get role => $_getSZ(3);
  @$pb.TagNumber(4)
  set role($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRole() => $_has(3);
  @$pb.TagNumber(4)
  void clearRole() => $_clearField(4);
}

class CreateEmployeeResponse extends $pb.GeneratedMessage {
  factory CreateEmployeeResponse({
    Employee? employee,
  }) {
    final result = CreateEmployeeResponse._();
    if (employee != null) result.employee = employee;
    return result;
  }

  CreateEmployeeResponse._();

  factory CreateEmployeeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEmployeeResponse()..mergeFromBuffer(data, registry);
  factory CreateEmployeeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEmployeeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateEmployeeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateEmployeeResponse.$_createMessage)
    ..aOM<Employee>(1, _omitFieldNames ? '' : 'employee',
        subBuilder: Employee.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEmployeeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEmployeeResponse copyWith(
          void Function(CreateEmployeeResponse) updates) =>
      super.copyWith((message) => updates(message as CreateEmployeeResponse))
          as CreateEmployeeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateEmployeeResponse() / CreateEmployeeResponse.new instead')
  static CreateEmployeeResponse create() => CreateEmployeeResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateEmployeeResponse._();
  @$core.override
  CreateEmployeeResponse createEmptyInstance() => CreateEmployeeResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateEmployeeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateEmployeeResponse>(
          CreateEmployeeResponse.$_createMessage);
  static CreateEmployeeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Employee get employee => $_getN(0);
  @$pb.TagNumber(1)
  set employee(Employee value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployee() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployee() => $_clearField(1);
  @$pb.TagNumber(1)
  Employee ensureEmployee() => $_ensure(0);
}

class UpdateEmployeeRequest extends $pb.GeneratedMessage {
  factory UpdateEmployeeRequest({
    $core.String? id,
    $core.String? name,
    $core.String? phone,
    $core.String? role,
    $core.bool? isActive,
  }) {
    final result = UpdateEmployeeRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (phone != null) result.phone = phone;
    if (role != null) result.role = role;
    if (isActive != null) result.isActive = isActive;
    return result;
  }

  UpdateEmployeeRequest._();

  factory UpdateEmployeeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateEmployeeRequest()..mergeFromBuffer(data, registry);
  factory UpdateEmployeeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateEmployeeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateEmployeeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateEmployeeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'phone')
    ..aOS(4, _omitFieldNames ? '' : 'role')
    ..aOB(5, _omitFieldNames ? '' : 'isActive')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateEmployeeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateEmployeeRequest copyWith(
          void Function(UpdateEmployeeRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateEmployeeRequest))
          as UpdateEmployeeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateEmployeeRequest() / UpdateEmployeeRequest.new instead')
  static UpdateEmployeeRequest create() => UpdateEmployeeRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateEmployeeRequest._();
  @$core.override
  UpdateEmployeeRequest createEmptyInstance() => UpdateEmployeeRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateEmployeeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateEmployeeRequest>(
          UpdateEmployeeRequest.$_createMessage);
  static UpdateEmployeeRequest? _defaultInstance;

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
  $core.String get phone => $_getSZ(2);
  @$pb.TagNumber(3)
  set phone($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPhone() => $_has(2);
  @$pb.TagNumber(3)
  void clearPhone() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get role => $_getSZ(3);
  @$pb.TagNumber(4)
  set role($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRole() => $_has(3);
  @$pb.TagNumber(4)
  void clearRole() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isActive => $_getBF(4);
  @$pb.TagNumber(5)
  set isActive($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsActive() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsActive() => $_clearField(5);
}

class UpdateEmployeeResponse extends $pb.GeneratedMessage {
  factory UpdateEmployeeResponse({
    Employee? employee,
  }) {
    final result = UpdateEmployeeResponse._();
    if (employee != null) result.employee = employee;
    return result;
  }

  UpdateEmployeeResponse._();

  factory UpdateEmployeeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateEmployeeResponse()..mergeFromBuffer(data, registry);
  factory UpdateEmployeeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateEmployeeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateEmployeeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateEmployeeResponse.$_createMessage)
    ..aOM<Employee>(1, _omitFieldNames ? '' : 'employee',
        subBuilder: Employee.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateEmployeeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateEmployeeResponse copyWith(
          void Function(UpdateEmployeeResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateEmployeeResponse))
          as UpdateEmployeeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateEmployeeResponse() / UpdateEmployeeResponse.new instead')
  static UpdateEmployeeResponse create() => UpdateEmployeeResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateEmployeeResponse._();
  @$core.override
  UpdateEmployeeResponse createEmptyInstance() => UpdateEmployeeResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateEmployeeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateEmployeeResponse>(
          UpdateEmployeeResponse.$_createMessage);
  static UpdateEmployeeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Employee get employee => $_getN(0);
  @$pb.TagNumber(1)
  set employee(Employee value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployee() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployee() => $_clearField(1);
  @$pb.TagNumber(1)
  Employee ensureEmployee() => $_ensure(0);
}

class RemoveEmployeeRequest extends $pb.GeneratedMessage {
  factory RemoveEmployeeRequest({
    $core.String? id,
  }) {
    final result = RemoveEmployeeRequest._();
    if (id != null) result.id = id;
    return result;
  }

  RemoveEmployeeRequest._();

  factory RemoveEmployeeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEmployeeRequest()..mergeFromBuffer(data, registry);
  factory RemoveEmployeeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEmployeeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveEmployeeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: RemoveEmployeeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEmployeeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEmployeeRequest copyWith(
          void Function(RemoveEmployeeRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveEmployeeRequest))
          as RemoveEmployeeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveEmployeeRequest() / RemoveEmployeeRequest.new instead')
  static RemoveEmployeeRequest create() => RemoveEmployeeRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveEmployeeRequest._();
  @$core.override
  RemoveEmployeeRequest createEmptyInstance() => RemoveEmployeeRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveEmployeeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveEmployeeRequest>(
          RemoveEmployeeRequest.$_createMessage);
  static RemoveEmployeeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class RemoveEmployeeResponse extends $pb.GeneratedMessage {
  factory RemoveEmployeeResponse({
    Employee? employee,
  }) {
    final result = RemoveEmployeeResponse._();
    if (employee != null) result.employee = employee;
    return result;
  }

  RemoveEmployeeResponse._();

  factory RemoveEmployeeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEmployeeResponse()..mergeFromBuffer(data, registry);
  factory RemoveEmployeeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEmployeeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveEmployeeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: RemoveEmployeeResponse.$_createMessage)
    ..aOM<Employee>(1, _omitFieldNames ? '' : 'employee',
        subBuilder: Employee.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEmployeeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEmployeeResponse copyWith(
          void Function(RemoveEmployeeResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveEmployeeResponse))
          as RemoveEmployeeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveEmployeeResponse() / RemoveEmployeeResponse.new instead')
  static RemoveEmployeeResponse create() => RemoveEmployeeResponse._();
  static $pb.GeneratedMessage $_createMessage() => RemoveEmployeeResponse._();
  @$core.override
  RemoveEmployeeResponse createEmptyInstance() => RemoveEmployeeResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveEmployeeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveEmployeeResponse>(
          RemoveEmployeeResponse.$_createMessage);
  static RemoveEmployeeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Employee get employee => $_getN(0);
  @$pb.TagNumber(1)
  set employee(Employee value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployee() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployee() => $_clearField(1);
  @$pb.TagNumber(1)
  Employee ensureEmployee() => $_ensure(0);
}

class EmployeeServiceApi {
  final $pb.RpcClient _client;

  EmployeeServiceApi(this._client);

  $async.Future<GetMeResponse> getMe(
          $pb.ClientContext? ctx, GetMeRequest request) =>
      _client.invoke<GetMeResponse>(
          ctx, 'EmployeeService', 'GetMe', request, GetMeResponse());
  $async.Future<ListEmployeesResponse> listEmployees(
          $pb.ClientContext? ctx, ListEmployeesRequest request) =>
      _client.invoke<ListEmployeesResponse>(ctx, 'EmployeeService',
          'ListEmployees', request, ListEmployeesResponse());
  $async.Future<CreateEmployeeResponse> createEmployee(
          $pb.ClientContext? ctx, CreateEmployeeRequest request) =>
      _client.invoke<CreateEmployeeResponse>(ctx, 'EmployeeService',
          'CreateEmployee', request, CreateEmployeeResponse());
  $async.Future<UpdateEmployeeResponse> updateEmployee(
          $pb.ClientContext? ctx, UpdateEmployeeRequest request) =>
      _client.invoke<UpdateEmployeeResponse>(ctx, 'EmployeeService',
          'UpdateEmployee', request, UpdateEmployeeResponse());
  $async.Future<RemoveEmployeeResponse> removeEmployee(
          $pb.ClientContext? ctx, RemoveEmployeeRequest request) =>
      _client.invoke<RemoveEmployeeResponse>(ctx, 'EmployeeService',
          'RemoveEmployee', request, RemoveEmployeeResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
