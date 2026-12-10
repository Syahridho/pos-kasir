// This is a generated file - do not edit.
//
// Generated from pos/v1/product.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ProductCategory extends $pb.GeneratedMessage {
  factory ProductCategory({
    $core.String? id,
    $core.String? name,
    $core.int? sortOrder,
    $core.int? productCount,
  }) {
    final result = ProductCategory._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (sortOrder != null) result.sortOrder = sortOrder;
    if (productCount != null) result.productCount = productCount;
    return result;
  }

  ProductCategory._();

  factory ProductCategory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProductCategory()..mergeFromBuffer(data, registry);
  factory ProductCategory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProductCategory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProductCategory',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ProductCategory.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aI(3, _omitFieldNames ? '' : 'sortOrder')
    ..aI(4, _omitFieldNames ? '' : 'productCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductCategory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductCategory copyWith(void Function(ProductCategory) updates) =>
      super.copyWith((message) => updates(message as ProductCategory))
          as ProductCategory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ProductCategory() / ProductCategory.new instead')
  static ProductCategory create() => ProductCategory._();
  static $pb.GeneratedMessage $_createMessage() => ProductCategory._();
  @$core.override
  ProductCategory createEmptyInstance() => ProductCategory._();
  @$core.pragma('dart2js:noInline')
  static ProductCategory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ProductCategory>(
          ProductCategory.$_createMessage);
  static ProductCategory? _defaultInstance;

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
  $core.int get sortOrder => $_getIZ(2);
  @$pb.TagNumber(3)
  set sortOrder($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSortOrder() => $_has(2);
  @$pb.TagNumber(3)
  void clearSortOrder() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get productCount => $_getIZ(3);
  @$pb.TagNumber(4)
  set productCount($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasProductCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearProductCount() => $_clearField(4);
}

class Product extends $pb.GeneratedMessage {
  factory Product({
    $core.String? id,
    $core.String? name,
    $fixnum.Int64? price,
    $core.bool? isActive,
    $core.String? imageUrl,
    $core.String? categoryId,
    $core.bool? trackStock,
    $core.int? stockQuantity,
    $core.int? lowStockThreshold,
    $core.String? archivedAt,
    $core.String? updatedAt,
  }) {
    final result = Product._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (price != null) result.price = price;
    if (isActive != null) result.isActive = isActive;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (categoryId != null) result.categoryId = categoryId;
    if (trackStock != null) result.trackStock = trackStock;
    if (stockQuantity != null) result.stockQuantity = stockQuantity;
    if (lowStockThreshold != null) result.lowStockThreshold = lowStockThreshold;
    if (archivedAt != null) result.archivedAt = archivedAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    return result;
  }

  Product._();

  factory Product.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Product()..mergeFromBuffer(data, registry);
  factory Product.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Product()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Product',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: Product.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aInt64(3, _omitFieldNames ? '' : 'price')
    ..aOB(4, _omitFieldNames ? '' : 'isActive')
    ..aOS(5, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(6, _omitFieldNames ? '' : 'categoryId')
    ..aOB(7, _omitFieldNames ? '' : 'trackStock')
    ..aI(8, _omitFieldNames ? '' : 'stockQuantity')
    ..aI(9, _omitFieldNames ? '' : 'lowStockThreshold')
    ..aOS(10, _omitFieldNames ? '' : 'archivedAt')
    ..aOS(11, _omitFieldNames ? '' : 'updatedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Product clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Product copyWith(void Function(Product) updates) =>
      super.copyWith((message) => updates(message as Product)) as Product;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Product() / Product.new instead')
  static Product create() => Product._();
  static $pb.GeneratedMessage $_createMessage() => Product._();
  @$core.override
  Product createEmptyInstance() => Product._();
  @$core.pragma('dart2js:noInline')
  static Product getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Product>(Product.$_createMessage);
  static Product? _defaultInstance;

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
  $fixnum.Int64 get price => $_getI64(2);
  @$pb.TagNumber(3)
  set price($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPrice() => $_has(2);
  @$pb.TagNumber(3)
  void clearPrice() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isActive => $_getBF(3);
  @$pb.TagNumber(4)
  set isActive($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsActive() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsActive() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get imageUrl => $_getSZ(4);
  @$pb.TagNumber(5)
  set imageUrl($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasImageUrl() => $_has(4);
  @$pb.TagNumber(5)
  void clearImageUrl() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get categoryId => $_getSZ(5);
  @$pb.TagNumber(6)
  set categoryId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCategoryId() => $_has(5);
  @$pb.TagNumber(6)
  void clearCategoryId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get trackStock => $_getBF(6);
  @$pb.TagNumber(7)
  set trackStock($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTrackStock() => $_has(6);
  @$pb.TagNumber(7)
  void clearTrackStock() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get stockQuantity => $_getIZ(7);
  @$pb.TagNumber(8)
  set stockQuantity($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStockQuantity() => $_has(7);
  @$pb.TagNumber(8)
  void clearStockQuantity() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get lowStockThreshold => $_getIZ(8);
  @$pb.TagNumber(9)
  set lowStockThreshold($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasLowStockThreshold() => $_has(8);
  @$pb.TagNumber(9)
  void clearLowStockThreshold() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get archivedAt => $_getSZ(9);
  @$pb.TagNumber(10)
  set archivedAt($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasArchivedAt() => $_has(9);
  @$pb.TagNumber(10)
  void clearArchivedAt() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get updatedAt => $_getSZ(10);
  @$pb.TagNumber(11)
  set updatedAt($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasUpdatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearUpdatedAt() => $_clearField(11);
}

class StockMovement extends $pb.GeneratedMessage {
  factory StockMovement({
    $core.String? id,
    $core.String? productId,
    $core.String? type,
    $core.int? quantityDelta,
    $core.int? quantityAfter,
    $core.String? note,
    $core.String? referenceId,
    $core.String? createdByName,
    $core.String? createdAt,
  }) {
    final result = StockMovement._();
    if (id != null) result.id = id;
    if (productId != null) result.productId = productId;
    if (type != null) result.type = type;
    if (quantityDelta != null) result.quantityDelta = quantityDelta;
    if (quantityAfter != null) result.quantityAfter = quantityAfter;
    if (note != null) result.note = note;
    if (referenceId != null) result.referenceId = referenceId;
    if (createdByName != null) result.createdByName = createdByName;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  StockMovement._();

  factory StockMovement.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StockMovement()..mergeFromBuffer(data, registry);
  factory StockMovement.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StockMovement()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StockMovement',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: StockMovement.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aOS(3, _omitFieldNames ? '' : 'type')
    ..aI(4, _omitFieldNames ? '' : 'quantityDelta')
    ..aI(5, _omitFieldNames ? '' : 'quantityAfter')
    ..aOS(6, _omitFieldNames ? '' : 'note')
    ..aOS(7, _omitFieldNames ? '' : 'referenceId')
    ..aOS(8, _omitFieldNames ? '' : 'createdByName')
    ..aOS(9, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StockMovement clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StockMovement copyWith(void Function(StockMovement) updates) =>
      super.copyWith((message) => updates(message as StockMovement))
          as StockMovement;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StockMovement() / StockMovement.new instead')
  static StockMovement create() => StockMovement._();
  static $pb.GeneratedMessage $_createMessage() => StockMovement._();
  @$core.override
  StockMovement createEmptyInstance() => StockMovement._();
  @$core.pragma('dart2js:noInline')
  static StockMovement getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StockMovement>(
          StockMovement.$_createMessage);
  static StockMovement? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get productId => $_getSZ(1);
  @$pb.TagNumber(2)
  set productId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProductId() => $_has(1);
  @$pb.TagNumber(2)
  void clearProductId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get type => $_getSZ(2);
  @$pb.TagNumber(3)
  set type($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get quantityDelta => $_getIZ(3);
  @$pb.TagNumber(4)
  set quantityDelta($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasQuantityDelta() => $_has(3);
  @$pb.TagNumber(4)
  void clearQuantityDelta() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get quantityAfter => $_getIZ(4);
  @$pb.TagNumber(5)
  set quantityAfter($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasQuantityAfter() => $_has(4);
  @$pb.TagNumber(5)
  void clearQuantityAfter() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get note => $_getSZ(5);
  @$pb.TagNumber(6)
  set note($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNote() => $_has(5);
  @$pb.TagNumber(6)
  void clearNote() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get referenceId => $_getSZ(6);
  @$pb.TagNumber(7)
  set referenceId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasReferenceId() => $_has(6);
  @$pb.TagNumber(7)
  void clearReferenceId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get createdByName => $_getSZ(7);
  @$pb.TagNumber(8)
  set createdByName($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedByName() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedByName() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get createdAt => $_getSZ(8);
  @$pb.TagNumber(9)
  set createdAt($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCreatedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearCreatedAt() => $_clearField(9);
}

class CreateProductRequest extends $pb.GeneratedMessage {
  factory CreateProductRequest({
    $core.String? name,
    $fixnum.Int64? price,
    $core.String? imageUrl,
    $core.String? categoryId,
  }) {
    final result = CreateProductRequest._();
    if (name != null) result.name = name;
    if (price != null) result.price = price;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (categoryId != null) result.categoryId = categoryId;
    return result;
  }

  CreateProductRequest._();

  factory CreateProductRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductRequest()..mergeFromBuffer(data, registry);
  factory CreateProductRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateProductRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateProductRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aInt64(2, _omitFieldNames ? '' : 'price')
    ..aOS(3, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(4, _omitFieldNames ? '' : 'categoryId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductRequest copyWith(void Function(CreateProductRequest) updates) =>
      super.copyWith((message) => updates(message as CreateProductRequest))
          as CreateProductRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateProductRequest() / CreateProductRequest.new instead')
  static CreateProductRequest create() => CreateProductRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateProductRequest._();
  @$core.override
  CreateProductRequest createEmptyInstance() => CreateProductRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateProductRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateProductRequest>(
          CreateProductRequest.$_createMessage);
  static CreateProductRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get price => $_getI64(1);
  @$pb.TagNumber(2)
  set price($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPrice() => $_has(1);
  @$pb.TagNumber(2)
  void clearPrice() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get imageUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set imageUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasImageUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearImageUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get categoryId => $_getSZ(3);
  @$pb.TagNumber(4)
  set categoryId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCategoryId() => $_has(3);
  @$pb.TagNumber(4)
  void clearCategoryId() => $_clearField(4);
}

class CreateProductResponse extends $pb.GeneratedMessage {
  factory CreateProductResponse({
    Product? product,
  }) {
    final result = CreateProductResponse._();
    if (product != null) result.product = product;
    return result;
  }

  CreateProductResponse._();

  factory CreateProductResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductResponse()..mergeFromBuffer(data, registry);
  factory CreateProductResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateProductResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateProductResponse.$_createMessage)
    ..aOM<Product>(1, _omitFieldNames ? '' : 'product',
        subBuilder: Product.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductResponse copyWith(
          void Function(CreateProductResponse) updates) =>
      super.copyWith((message) => updates(message as CreateProductResponse))
          as CreateProductResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateProductResponse() / CreateProductResponse.new instead')
  static CreateProductResponse create() => CreateProductResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateProductResponse._();
  @$core.override
  CreateProductResponse createEmptyInstance() => CreateProductResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateProductResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateProductResponse>(
          CreateProductResponse.$_createMessage);
  static CreateProductResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Product get product => $_getN(0);
  @$pb.TagNumber(1)
  set product(Product value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProduct() => $_has(0);
  @$pb.TagNumber(1)
  void clearProduct() => $_clearField(1);
  @$pb.TagNumber(1)
  Product ensureProduct() => $_ensure(0);
}

class ListProductsRequest extends $pb.GeneratedMessage {
  factory ListProductsRequest({
    $core.bool? includeArchived,
    $core.String? search,
    $core.String? categoryId,
  }) {
    final result = ListProductsRequest._();
    if (includeArchived != null) result.includeArchived = includeArchived;
    if (search != null) result.search = search;
    if (categoryId != null) result.categoryId = categoryId;
    return result;
  }

  ListProductsRequest._();

  factory ListProductsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductsRequest()..mergeFromBuffer(data, registry);
  factory ListProductsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListProductsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListProductsRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'includeArchived')
    ..aOS(2, _omitFieldNames ? '' : 'search')
    ..aOS(3, _omitFieldNames ? '' : 'categoryId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductsRequest copyWith(void Function(ListProductsRequest) updates) =>
      super.copyWith((message) => updates(message as ListProductsRequest))
          as ListProductsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListProductsRequest() / ListProductsRequest.new instead')
  static ListProductsRequest create() => ListProductsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListProductsRequest._();
  @$core.override
  ListProductsRequest createEmptyInstance() => ListProductsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListProductsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListProductsRequest>(
          ListProductsRequest.$_createMessage);
  static ListProductsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get includeArchived => $_getBF(0);
  @$pb.TagNumber(1)
  set includeArchived($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIncludeArchived() => $_has(0);
  @$pb.TagNumber(1)
  void clearIncludeArchived() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get search => $_getSZ(1);
  @$pb.TagNumber(2)
  set search($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSearch() => $_has(1);
  @$pb.TagNumber(2)
  void clearSearch() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get categoryId => $_getSZ(2);
  @$pb.TagNumber(3)
  set categoryId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategoryId() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategoryId() => $_clearField(3);
}

class ListProductsResponse extends $pb.GeneratedMessage {
  factory ListProductsResponse({
    $core.Iterable<Product>? products,
  }) {
    final result = ListProductsResponse._();
    if (products != null) result.products.addAll(products);
    return result;
  }

  ListProductsResponse._();

  factory ListProductsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductsResponse()..mergeFromBuffer(data, registry);
  factory ListProductsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListProductsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListProductsResponse.$_createMessage)
    ..pPM<Product>(1, _omitFieldNames ? '' : 'products',
        subBuilder: Product.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductsResponse copyWith(void Function(ListProductsResponse) updates) =>
      super.copyWith((message) => updates(message as ListProductsResponse))
          as ListProductsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListProductsResponse() / ListProductsResponse.new instead')
  static ListProductsResponse create() => ListProductsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListProductsResponse._();
  @$core.override
  ListProductsResponse createEmptyInstance() => ListProductsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListProductsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListProductsResponse>(
          ListProductsResponse.$_createMessage);
  static ListProductsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Product> get products => $_getList(0);
}

class ListProductCategoriesRequest extends $pb.GeneratedMessage {
  factory ListProductCategoriesRequest() => ListProductCategoriesRequest._();

  ListProductCategoriesRequest._();

  factory ListProductCategoriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductCategoriesRequest()..mergeFromBuffer(data, registry);
  factory ListProductCategoriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductCategoriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListProductCategoriesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListProductCategoriesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductCategoriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductCategoriesRequest copyWith(
          void Function(ListProductCategoriesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListProductCategoriesRequest))
          as ListProductCategoriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListProductCategoriesRequest() / ListProductCategoriesRequest.new instead')
  static ListProductCategoriesRequest create() =>
      ListProductCategoriesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListProductCategoriesRequest._();
  @$core.override
  ListProductCategoriesRequest createEmptyInstance() =>
      ListProductCategoriesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListProductCategoriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListProductCategoriesRequest>(
          ListProductCategoriesRequest.$_createMessage);
  static ListProductCategoriesRequest? _defaultInstance;
}

class ListProductCategoriesResponse extends $pb.GeneratedMessage {
  factory ListProductCategoriesResponse({
    $core.Iterable<ProductCategory>? categories,
    $core.int? uncategorizedCount,
  }) {
    final result = ListProductCategoriesResponse._();
    if (categories != null) result.categories.addAll(categories);
    if (uncategorizedCount != null)
      result.uncategorizedCount = uncategorizedCount;
    return result;
  }

  ListProductCategoriesResponse._();

  factory ListProductCategoriesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductCategoriesResponse()..mergeFromBuffer(data, registry);
  factory ListProductCategoriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListProductCategoriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListProductCategoriesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListProductCategoriesResponse.$_createMessage)
    ..pPM<ProductCategory>(1, _omitFieldNames ? '' : 'categories',
        subBuilder: ProductCategory.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'uncategorizedCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductCategoriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListProductCategoriesResponse copyWith(
          void Function(ListProductCategoriesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListProductCategoriesResponse))
          as ListProductCategoriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListProductCategoriesResponse() / ListProductCategoriesResponse.new instead')
  static ListProductCategoriesResponse create() =>
      ListProductCategoriesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListProductCategoriesResponse._();
  @$core.override
  ListProductCategoriesResponse createEmptyInstance() =>
      ListProductCategoriesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListProductCategoriesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListProductCategoriesResponse>(
          ListProductCategoriesResponse.$_createMessage);
  static ListProductCategoriesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ProductCategory> get categories => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get uncategorizedCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set uncategorizedCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUncategorizedCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearUncategorizedCount() => $_clearField(2);
}

class UpdateProductRequest extends $pb.GeneratedMessage {
  factory UpdateProductRequest({
    $core.String? id,
    $core.String? name,
    $fixnum.Int64? price,
    $core.String? categoryId,
    $core.String? imageUrl,
    $core.bool? clearImage,
    $core.String? updatedAt,
  }) {
    final result = UpdateProductRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (price != null) result.price = price;
    if (categoryId != null) result.categoryId = categoryId;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (clearImage != null) result.clearImage = clearImage;
    if (updatedAt != null) result.updatedAt = updatedAt;
    return result;
  }

  UpdateProductRequest._();

  factory UpdateProductRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductRequest()..mergeFromBuffer(data, registry);
  factory UpdateProductRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProductRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateProductRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aInt64(3, _omitFieldNames ? '' : 'price')
    ..aOS(4, _omitFieldNames ? '' : 'categoryId')
    ..aOS(5, _omitFieldNames ? '' : 'imageUrl')
    ..aOB(6, _omitFieldNames ? '' : 'clearImage')
    ..aOS(7, _omitFieldNames ? '' : 'updatedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductRequest copyWith(void Function(UpdateProductRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateProductRequest))
          as UpdateProductRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateProductRequest() / UpdateProductRequest.new instead')
  static UpdateProductRequest create() => UpdateProductRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateProductRequest._();
  @$core.override
  UpdateProductRequest createEmptyInstance() => UpdateProductRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateProductRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateProductRequest>(
          UpdateProductRequest.$_createMessage);
  static UpdateProductRequest? _defaultInstance;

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
  $fixnum.Int64 get price => $_getI64(2);
  @$pb.TagNumber(3)
  set price($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPrice() => $_has(2);
  @$pb.TagNumber(3)
  void clearPrice() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get categoryId => $_getSZ(3);
  @$pb.TagNumber(4)
  set categoryId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCategoryId() => $_has(3);
  @$pb.TagNumber(4)
  void clearCategoryId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get imageUrl => $_getSZ(4);
  @$pb.TagNumber(5)
  set imageUrl($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasImageUrl() => $_has(4);
  @$pb.TagNumber(5)
  void clearImageUrl() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get clearImage => $_getBF(5);
  @$pb.TagNumber(6)
  set clearImage($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasClearImage() => $_has(5);
  @$pb.TagNumber(6)
  void clearClearImage() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get updatedAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set updatedAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUpdatedAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearUpdatedAt() => $_clearField(7);
}

class UpdateProductResponse extends $pb.GeneratedMessage {
  factory UpdateProductResponse({
    Product? product,
  }) {
    final result = UpdateProductResponse._();
    if (product != null) result.product = product;
    return result;
  }

  UpdateProductResponse._();

  factory UpdateProductResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductResponse()..mergeFromBuffer(data, registry);
  factory UpdateProductResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProductResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateProductResponse.$_createMessage)
    ..aOM<Product>(1, _omitFieldNames ? '' : 'product',
        subBuilder: Product.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductResponse copyWith(
          void Function(UpdateProductResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateProductResponse))
          as UpdateProductResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateProductResponse() / UpdateProductResponse.new instead')
  static UpdateProductResponse create() => UpdateProductResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateProductResponse._();
  @$core.override
  UpdateProductResponse createEmptyInstance() => UpdateProductResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateProductResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateProductResponse>(
          UpdateProductResponse.$_createMessage);
  static UpdateProductResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Product get product => $_getN(0);
  @$pb.TagNumber(1)
  set product(Product value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProduct() => $_has(0);
  @$pb.TagNumber(1)
  void clearProduct() => $_clearField(1);
  @$pb.TagNumber(1)
  Product ensureProduct() => $_ensure(0);
}

class ArchiveProductRequest extends $pb.GeneratedMessage {
  factory ArchiveProductRequest({
    $core.String? id,
  }) {
    final result = ArchiveProductRequest._();
    if (id != null) result.id = id;
    return result;
  }

  ArchiveProductRequest._();

  factory ArchiveProductRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveProductRequest()..mergeFromBuffer(data, registry);
  factory ArchiveProductRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveProductRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ArchiveProductRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ArchiveProductRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveProductRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveProductRequest copyWith(
          void Function(ArchiveProductRequest) updates) =>
      super.copyWith((message) => updates(message as ArchiveProductRequest))
          as ArchiveProductRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ArchiveProductRequest() / ArchiveProductRequest.new instead')
  static ArchiveProductRequest create() => ArchiveProductRequest._();
  static $pb.GeneratedMessage $_createMessage() => ArchiveProductRequest._();
  @$core.override
  ArchiveProductRequest createEmptyInstance() => ArchiveProductRequest._();
  @$core.pragma('dart2js:noInline')
  static ArchiveProductRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ArchiveProductRequest>(
          ArchiveProductRequest.$_createMessage);
  static ArchiveProductRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ArchiveProductResponse extends $pb.GeneratedMessage {
  factory ArchiveProductResponse({
    Product? product,
  }) {
    final result = ArchiveProductResponse._();
    if (product != null) result.product = product;
    return result;
  }

  ArchiveProductResponse._();

  factory ArchiveProductResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveProductResponse()..mergeFromBuffer(data, registry);
  factory ArchiveProductResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveProductResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ArchiveProductResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ArchiveProductResponse.$_createMessage)
    ..aOM<Product>(1, _omitFieldNames ? '' : 'product',
        subBuilder: Product.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveProductResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveProductResponse copyWith(
          void Function(ArchiveProductResponse) updates) =>
      super.copyWith((message) => updates(message as ArchiveProductResponse))
          as ArchiveProductResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ArchiveProductResponse() / ArchiveProductResponse.new instead')
  static ArchiveProductResponse create() => ArchiveProductResponse._();
  static $pb.GeneratedMessage $_createMessage() => ArchiveProductResponse._();
  @$core.override
  ArchiveProductResponse createEmptyInstance() => ArchiveProductResponse._();
  @$core.pragma('dart2js:noInline')
  static ArchiveProductResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ArchiveProductResponse>(
          ArchiveProductResponse.$_createMessage);
  static ArchiveProductResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Product get product => $_getN(0);
  @$pb.TagNumber(1)
  set product(Product value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProduct() => $_has(0);
  @$pb.TagNumber(1)
  void clearProduct() => $_clearField(1);
  @$pb.TagNumber(1)
  Product ensureProduct() => $_ensure(0);
}

class RestoreProductRequest extends $pb.GeneratedMessage {
  factory RestoreProductRequest({
    $core.String? id,
  }) {
    final result = RestoreProductRequest._();
    if (id != null) result.id = id;
    return result;
  }

  RestoreProductRequest._();

  factory RestoreProductRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreProductRequest()..mergeFromBuffer(data, registry);
  factory RestoreProductRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreProductRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreProductRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: RestoreProductRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreProductRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreProductRequest copyWith(
          void Function(RestoreProductRequest) updates) =>
      super.copyWith((message) => updates(message as RestoreProductRequest))
          as RestoreProductRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RestoreProductRequest() / RestoreProductRequest.new instead')
  static RestoreProductRequest create() => RestoreProductRequest._();
  static $pb.GeneratedMessage $_createMessage() => RestoreProductRequest._();
  @$core.override
  RestoreProductRequest createEmptyInstance() => RestoreProductRequest._();
  @$core.pragma('dart2js:noInline')
  static RestoreProductRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestoreProductRequest>(
          RestoreProductRequest.$_createMessage);
  static RestoreProductRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class RestoreProductResponse extends $pb.GeneratedMessage {
  factory RestoreProductResponse({
    Product? product,
  }) {
    final result = RestoreProductResponse._();
    if (product != null) result.product = product;
    return result;
  }

  RestoreProductResponse._();

  factory RestoreProductResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreProductResponse()..mergeFromBuffer(data, registry);
  factory RestoreProductResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestoreProductResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestoreProductResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: RestoreProductResponse.$_createMessage)
    ..aOM<Product>(1, _omitFieldNames ? '' : 'product',
        subBuilder: Product.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreProductResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestoreProductResponse copyWith(
          void Function(RestoreProductResponse) updates) =>
      super.copyWith((message) => updates(message as RestoreProductResponse))
          as RestoreProductResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RestoreProductResponse() / RestoreProductResponse.new instead')
  static RestoreProductResponse create() => RestoreProductResponse._();
  static $pb.GeneratedMessage $_createMessage() => RestoreProductResponse._();
  @$core.override
  RestoreProductResponse createEmptyInstance() => RestoreProductResponse._();
  @$core.pragma('dart2js:noInline')
  static RestoreProductResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestoreProductResponse>(
          RestoreProductResponse.$_createMessage);
  static RestoreProductResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Product get product => $_getN(0);
  @$pb.TagNumber(1)
  set product(Product value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProduct() => $_has(0);
  @$pb.TagNumber(1)
  void clearProduct() => $_clearField(1);
  @$pb.TagNumber(1)
  Product ensureProduct() => $_ensure(0);
}

class CreateProductCategoryRequest extends $pb.GeneratedMessage {
  factory CreateProductCategoryRequest({
    $core.String? name,
  }) {
    final result = CreateProductCategoryRequest._();
    if (name != null) result.name = name;
    return result;
  }

  CreateProductCategoryRequest._();

  factory CreateProductCategoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductCategoryRequest()..mergeFromBuffer(data, registry);
  factory CreateProductCategoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductCategoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateProductCategoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateProductCategoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductCategoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductCategoryRequest copyWith(
          void Function(CreateProductCategoryRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateProductCategoryRequest))
          as CreateProductCategoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateProductCategoryRequest() / CreateProductCategoryRequest.new instead')
  static CreateProductCategoryRequest create() =>
      CreateProductCategoryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateProductCategoryRequest._();
  @$core.override
  CreateProductCategoryRequest createEmptyInstance() =>
      CreateProductCategoryRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateProductCategoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateProductCategoryRequest>(
          CreateProductCategoryRequest.$_createMessage);
  static CreateProductCategoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class CreateProductCategoryResponse extends $pb.GeneratedMessage {
  factory CreateProductCategoryResponse({
    ProductCategory? category,
  }) {
    final result = CreateProductCategoryResponse._();
    if (category != null) result.category = category;
    return result;
  }

  CreateProductCategoryResponse._();

  factory CreateProductCategoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductCategoryResponse()..mergeFromBuffer(data, registry);
  factory CreateProductCategoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateProductCategoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateProductCategoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateProductCategoryResponse.$_createMessage)
    ..aOM<ProductCategory>(1, _omitFieldNames ? '' : 'category',
        subBuilder: ProductCategory.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductCategoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateProductCategoryResponse copyWith(
          void Function(CreateProductCategoryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateProductCategoryResponse))
          as CreateProductCategoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateProductCategoryResponse() / CreateProductCategoryResponse.new instead')
  static CreateProductCategoryResponse create() =>
      CreateProductCategoryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateProductCategoryResponse._();
  @$core.override
  CreateProductCategoryResponse createEmptyInstance() =>
      CreateProductCategoryResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateProductCategoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateProductCategoryResponse>(
          CreateProductCategoryResponse.$_createMessage);
  static CreateProductCategoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ProductCategory get category => $_getN(0);
  @$pb.TagNumber(1)
  set category(ProductCategory value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);
  @$pb.TagNumber(1)
  ProductCategory ensureCategory() => $_ensure(0);
}

class UpdateProductCategoryRequest extends $pb.GeneratedMessage {
  factory UpdateProductCategoryRequest({
    $core.String? id,
    $core.String? name,
  }) {
    final result = UpdateProductCategoryRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  UpdateProductCategoryRequest._();

  factory UpdateProductCategoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductCategoryRequest()..mergeFromBuffer(data, registry);
  factory UpdateProductCategoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductCategoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProductCategoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateProductCategoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductCategoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductCategoryRequest copyWith(
          void Function(UpdateProductCategoryRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateProductCategoryRequest))
          as UpdateProductCategoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateProductCategoryRequest() / UpdateProductCategoryRequest.new instead')
  static UpdateProductCategoryRequest create() =>
      UpdateProductCategoryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateProductCategoryRequest._();
  @$core.override
  UpdateProductCategoryRequest createEmptyInstance() =>
      UpdateProductCategoryRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateProductCategoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateProductCategoryRequest>(
          UpdateProductCategoryRequest.$_createMessage);
  static UpdateProductCategoryRequest? _defaultInstance;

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
}

class UpdateProductCategoryResponse extends $pb.GeneratedMessage {
  factory UpdateProductCategoryResponse({
    ProductCategory? category,
  }) {
    final result = UpdateProductCategoryResponse._();
    if (category != null) result.category = category;
    return result;
  }

  UpdateProductCategoryResponse._();

  factory UpdateProductCategoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductCategoryResponse()..mergeFromBuffer(data, registry);
  factory UpdateProductCategoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProductCategoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProductCategoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateProductCategoryResponse.$_createMessage)
    ..aOM<ProductCategory>(1, _omitFieldNames ? '' : 'category',
        subBuilder: ProductCategory.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductCategoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProductCategoryResponse copyWith(
          void Function(UpdateProductCategoryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateProductCategoryResponse))
          as UpdateProductCategoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateProductCategoryResponse() / UpdateProductCategoryResponse.new instead')
  static UpdateProductCategoryResponse create() =>
      UpdateProductCategoryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateProductCategoryResponse._();
  @$core.override
  UpdateProductCategoryResponse createEmptyInstance() =>
      UpdateProductCategoryResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateProductCategoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateProductCategoryResponse>(
          UpdateProductCategoryResponse.$_createMessage);
  static UpdateProductCategoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ProductCategory get category => $_getN(0);
  @$pb.TagNumber(1)
  set category(ProductCategory value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);
  @$pb.TagNumber(1)
  ProductCategory ensureCategory() => $_ensure(0);
}

class PreviewDeleteProductCategoryRequest extends $pb.GeneratedMessage {
  factory PreviewDeleteProductCategoryRequest({
    $core.String? id,
  }) {
    final result = PreviewDeleteProductCategoryRequest._();
    if (id != null) result.id = id;
    return result;
  }

  PreviewDeleteProductCategoryRequest._();

  factory PreviewDeleteProductCategoryRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewDeleteProductCategoryRequest()..mergeFromBuffer(data, registry);
  factory PreviewDeleteProductCategoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewDeleteProductCategoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreviewDeleteProductCategoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: PreviewDeleteProductCategoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewDeleteProductCategoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewDeleteProductCategoryRequest copyWith(
          void Function(PreviewDeleteProductCategoryRequest) updates) =>
      super.copyWith((message) =>
              updates(message as PreviewDeleteProductCategoryRequest))
          as PreviewDeleteProductCategoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PreviewDeleteProductCategoryRequest() / PreviewDeleteProductCategoryRequest.new instead')
  static PreviewDeleteProductCategoryRequest create() =>
      PreviewDeleteProductCategoryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PreviewDeleteProductCategoryRequest._();
  @$core.override
  PreviewDeleteProductCategoryRequest createEmptyInstance() =>
      PreviewDeleteProductCategoryRequest._();
  @$core.pragma('dart2js:noInline')
  static PreviewDeleteProductCategoryRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              PreviewDeleteProductCategoryRequest>(
          PreviewDeleteProductCategoryRequest.$_createMessage);
  static PreviewDeleteProductCategoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class PreviewDeleteProductCategoryResponse extends $pb.GeneratedMessage {
  factory PreviewDeleteProductCategoryResponse({
    $core.int? affectedProducts,
    $core.int? affectedDiscounts,
  }) {
    final result = PreviewDeleteProductCategoryResponse._();
    if (affectedProducts != null) result.affectedProducts = affectedProducts;
    if (affectedDiscounts != null) result.affectedDiscounts = affectedDiscounts;
    return result;
  }

  PreviewDeleteProductCategoryResponse._();

  factory PreviewDeleteProductCategoryResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewDeleteProductCategoryResponse()..mergeFromBuffer(data, registry);
  factory PreviewDeleteProductCategoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewDeleteProductCategoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreviewDeleteProductCategoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: PreviewDeleteProductCategoryResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'affectedProducts')
    ..aI(2, _omitFieldNames ? '' : 'affectedDiscounts')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewDeleteProductCategoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewDeleteProductCategoryResponse copyWith(
          void Function(PreviewDeleteProductCategoryResponse) updates) =>
      super.copyWith((message) =>
              updates(message as PreviewDeleteProductCategoryResponse))
          as PreviewDeleteProductCategoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PreviewDeleteProductCategoryResponse() / PreviewDeleteProductCategoryResponse.new instead')
  static PreviewDeleteProductCategoryResponse create() =>
      PreviewDeleteProductCategoryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PreviewDeleteProductCategoryResponse._();
  @$core.override
  PreviewDeleteProductCategoryResponse createEmptyInstance() =>
      PreviewDeleteProductCategoryResponse._();
  @$core.pragma('dart2js:noInline')
  static PreviewDeleteProductCategoryResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              PreviewDeleteProductCategoryResponse>(
          PreviewDeleteProductCategoryResponse.$_createMessage);
  static PreviewDeleteProductCategoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get affectedProducts => $_getIZ(0);
  @$pb.TagNumber(1)
  set affectedProducts($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAffectedProducts() => $_has(0);
  @$pb.TagNumber(1)
  void clearAffectedProducts() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get affectedDiscounts => $_getIZ(1);
  @$pb.TagNumber(2)
  set affectedDiscounts($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAffectedDiscounts() => $_has(1);
  @$pb.TagNumber(2)
  void clearAffectedDiscounts() => $_clearField(2);
}

class DeleteProductCategoryRequest extends $pb.GeneratedMessage {
  factory DeleteProductCategoryRequest({
    $core.String? id,
  }) {
    final result = DeleteProductCategoryRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteProductCategoryRequest._();

  factory DeleteProductCategoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProductCategoryRequest()..mergeFromBuffer(data, registry);
  factory DeleteProductCategoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProductCategoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteProductCategoryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DeleteProductCategoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProductCategoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProductCategoryRequest copyWith(
          void Function(DeleteProductCategoryRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteProductCategoryRequest))
          as DeleteProductCategoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteProductCategoryRequest() / DeleteProductCategoryRequest.new instead')
  static DeleteProductCategoryRequest create() =>
      DeleteProductCategoryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteProductCategoryRequest._();
  @$core.override
  DeleteProductCategoryRequest createEmptyInstance() =>
      DeleteProductCategoryRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteProductCategoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteProductCategoryRequest>(
          DeleteProductCategoryRequest.$_createMessage);
  static DeleteProductCategoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteProductCategoryResponse extends $pb.GeneratedMessage {
  factory DeleteProductCategoryResponse({
    $core.int? affectedProducts,
    $core.int? deactivatedDiscounts,
  }) {
    final result = DeleteProductCategoryResponse._();
    if (affectedProducts != null) result.affectedProducts = affectedProducts;
    if (deactivatedDiscounts != null)
      result.deactivatedDiscounts = deactivatedDiscounts;
    return result;
  }

  DeleteProductCategoryResponse._();

  factory DeleteProductCategoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProductCategoryResponse()..mergeFromBuffer(data, registry);
  factory DeleteProductCategoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProductCategoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteProductCategoryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DeleteProductCategoryResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'affectedProducts')
    ..aI(2, _omitFieldNames ? '' : 'deactivatedDiscounts')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProductCategoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProductCategoryResponse copyWith(
          void Function(DeleteProductCategoryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteProductCategoryResponse))
          as DeleteProductCategoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteProductCategoryResponse() / DeleteProductCategoryResponse.new instead')
  static DeleteProductCategoryResponse create() =>
      DeleteProductCategoryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteProductCategoryResponse._();
  @$core.override
  DeleteProductCategoryResponse createEmptyInstance() =>
      DeleteProductCategoryResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteProductCategoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteProductCategoryResponse>(
          DeleteProductCategoryResponse.$_createMessage);
  static DeleteProductCategoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get affectedProducts => $_getIZ(0);
  @$pb.TagNumber(1)
  set affectedProducts($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAffectedProducts() => $_has(0);
  @$pb.TagNumber(1)
  void clearAffectedProducts() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get deactivatedDiscounts => $_getIZ(1);
  @$pb.TagNumber(2)
  set deactivatedDiscounts($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeactivatedDiscounts() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeactivatedDiscounts() => $_clearField(2);
}

class ReorderProductCategoriesRequest extends $pb.GeneratedMessage {
  factory ReorderProductCategoriesRequest({
    $core.Iterable<$core.String>? ids,
  }) {
    final result = ReorderProductCategoriesRequest._();
    if (ids != null) result.ids.addAll(ids);
    return result;
  }

  ReorderProductCategoriesRequest._();

  factory ReorderProductCategoriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReorderProductCategoriesRequest()..mergeFromBuffer(data, registry);
  factory ReorderProductCategoriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReorderProductCategoriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReorderProductCategoriesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReorderProductCategoriesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ids')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReorderProductCategoriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReorderProductCategoriesRequest copyWith(
          void Function(ReorderProductCategoriesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ReorderProductCategoriesRequest))
          as ReorderProductCategoriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReorderProductCategoriesRequest() / ReorderProductCategoriesRequest.new instead')
  static ReorderProductCategoriesRequest create() =>
      ReorderProductCategoriesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReorderProductCategoriesRequest._();
  @$core.override
  ReorderProductCategoriesRequest createEmptyInstance() =>
      ReorderProductCategoriesRequest._();
  @$core.pragma('dart2js:noInline')
  static ReorderProductCategoriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReorderProductCategoriesRequest>(
          ReorderProductCategoriesRequest.$_createMessage);
  static ReorderProductCategoriesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ids => $_getList(0);
}

class ReorderProductCategoriesResponse extends $pb.GeneratedMessage {
  factory ReorderProductCategoriesResponse() =>
      ReorderProductCategoriesResponse._();

  ReorderProductCategoriesResponse._();

  factory ReorderProductCategoriesResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReorderProductCategoriesResponse()..mergeFromBuffer(data, registry);
  factory ReorderProductCategoriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReorderProductCategoriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReorderProductCategoriesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReorderProductCategoriesResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReorderProductCategoriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReorderProductCategoriesResponse copyWith(
          void Function(ReorderProductCategoriesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ReorderProductCategoriesResponse))
          as ReorderProductCategoriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReorderProductCategoriesResponse() / ReorderProductCategoriesResponse.new instead')
  static ReorderProductCategoriesResponse create() =>
      ReorderProductCategoriesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReorderProductCategoriesResponse._();
  @$core.override
  ReorderProductCategoriesResponse createEmptyInstance() =>
      ReorderProductCategoriesResponse._();
  @$core.pragma('dart2js:noInline')
  static ReorderProductCategoriesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReorderProductCategoriesResponse>(
          ReorderProductCategoriesResponse.$_createMessage);
  static ReorderProductCategoriesResponse? _defaultInstance;
}

class AddStockRequest extends $pb.GeneratedMessage {
  factory AddStockRequest({
    $core.String? productId,
    $core.int? quantity,
    $core.String? note,
  }) {
    final result = AddStockRequest._();
    if (productId != null) result.productId = productId;
    if (quantity != null) result.quantity = quantity;
    if (note != null) result.note = note;
    return result;
  }

  AddStockRequest._();

  factory AddStockRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddStockRequest()..mergeFromBuffer(data, registry);
  factory AddStockRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddStockRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddStockRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: AddStockRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aI(2, _omitFieldNames ? '' : 'quantity')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddStockRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddStockRequest copyWith(void Function(AddStockRequest) updates) =>
      super.copyWith((message) => updates(message as AddStockRequest))
          as AddStockRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddStockRequest() / AddStockRequest.new instead')
  static AddStockRequest create() => AddStockRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddStockRequest._();
  @$core.override
  AddStockRequest createEmptyInstance() => AddStockRequest._();
  @$core.pragma('dart2js:noInline')
  static AddStockRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddStockRequest>(
          AddStockRequest.$_createMessage);
  static AddStockRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get quantity => $_getIZ(1);
  @$pb.TagNumber(2)
  set quantity($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuantity() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuantity() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class AddStockResponse extends $pb.GeneratedMessage {
  factory AddStockResponse({
    Product? product,
    StockMovement? movement,
  }) {
    final result = AddStockResponse._();
    if (product != null) result.product = product;
    if (movement != null) result.movement = movement;
    return result;
  }

  AddStockResponse._();

  factory AddStockResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddStockResponse()..mergeFromBuffer(data, registry);
  factory AddStockResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddStockResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddStockResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: AddStockResponse.$_createMessage)
    ..aOM<Product>(1, _omitFieldNames ? '' : 'product',
        subBuilder: Product.$_createMessage)
    ..aOM<StockMovement>(2, _omitFieldNames ? '' : 'movement',
        subBuilder: StockMovement.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddStockResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddStockResponse copyWith(void Function(AddStockResponse) updates) =>
      super.copyWith((message) => updates(message as AddStockResponse))
          as AddStockResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddStockResponse() / AddStockResponse.new instead')
  static AddStockResponse create() => AddStockResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddStockResponse._();
  @$core.override
  AddStockResponse createEmptyInstance() => AddStockResponse._();
  @$core.pragma('dart2js:noInline')
  static AddStockResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddStockResponse>(
          AddStockResponse.$_createMessage);
  static AddStockResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Product get product => $_getN(0);
  @$pb.TagNumber(1)
  set product(Product value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProduct() => $_has(0);
  @$pb.TagNumber(1)
  void clearProduct() => $_clearField(1);
  @$pb.TagNumber(1)
  Product ensureProduct() => $_ensure(0);

  @$pb.TagNumber(2)
  StockMovement get movement => $_getN(1);
  @$pb.TagNumber(2)
  set movement(StockMovement value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMovement() => $_has(1);
  @$pb.TagNumber(2)
  void clearMovement() => $_clearField(2);
  @$pb.TagNumber(2)
  StockMovement ensureMovement() => $_ensure(1);
}

class AdjustStockRequest extends $pb.GeneratedMessage {
  factory AdjustStockRequest({
    $core.String? productId,
    $core.int? newQuantity,
    $core.String? note,
  }) {
    final result = AdjustStockRequest._();
    if (productId != null) result.productId = productId;
    if (newQuantity != null) result.newQuantity = newQuantity;
    if (note != null) result.note = note;
    return result;
  }

  AdjustStockRequest._();

  factory AdjustStockRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AdjustStockRequest()..mergeFromBuffer(data, registry);
  factory AdjustStockRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AdjustStockRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AdjustStockRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: AdjustStockRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aI(2, _omitFieldNames ? '' : 'newQuantity')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AdjustStockRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AdjustStockRequest copyWith(void Function(AdjustStockRequest) updates) =>
      super.copyWith((message) => updates(message as AdjustStockRequest))
          as AdjustStockRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AdjustStockRequest() / AdjustStockRequest.new instead')
  static AdjustStockRequest create() => AdjustStockRequest._();
  static $pb.GeneratedMessage $_createMessage() => AdjustStockRequest._();
  @$core.override
  AdjustStockRequest createEmptyInstance() => AdjustStockRequest._();
  @$core.pragma('dart2js:noInline')
  static AdjustStockRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AdjustStockRequest>(
          AdjustStockRequest.$_createMessage);
  static AdjustStockRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get newQuantity => $_getIZ(1);
  @$pb.TagNumber(2)
  set newQuantity($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewQuantity() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewQuantity() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class AdjustStockResponse extends $pb.GeneratedMessage {
  factory AdjustStockResponse({
    Product? product,
    StockMovement? movement,
  }) {
    final result = AdjustStockResponse._();
    if (product != null) result.product = product;
    if (movement != null) result.movement = movement;
    return result;
  }

  AdjustStockResponse._();

  factory AdjustStockResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AdjustStockResponse()..mergeFromBuffer(data, registry);
  factory AdjustStockResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AdjustStockResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AdjustStockResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: AdjustStockResponse.$_createMessage)
    ..aOM<Product>(1, _omitFieldNames ? '' : 'product',
        subBuilder: Product.$_createMessage)
    ..aOM<StockMovement>(2, _omitFieldNames ? '' : 'movement',
        subBuilder: StockMovement.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AdjustStockResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AdjustStockResponse copyWith(void Function(AdjustStockResponse) updates) =>
      super.copyWith((message) => updates(message as AdjustStockResponse))
          as AdjustStockResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use AdjustStockResponse() / AdjustStockResponse.new instead')
  static AdjustStockResponse create() => AdjustStockResponse._();
  static $pb.GeneratedMessage $_createMessage() => AdjustStockResponse._();
  @$core.override
  AdjustStockResponse createEmptyInstance() => AdjustStockResponse._();
  @$core.pragma('dart2js:noInline')
  static AdjustStockResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AdjustStockResponse>(
          AdjustStockResponse.$_createMessage);
  static AdjustStockResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Product get product => $_getN(0);
  @$pb.TagNumber(1)
  set product(Product value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProduct() => $_has(0);
  @$pb.TagNumber(1)
  void clearProduct() => $_clearField(1);
  @$pb.TagNumber(1)
  Product ensureProduct() => $_ensure(0);

  @$pb.TagNumber(2)
  StockMovement get movement => $_getN(1);
  @$pb.TagNumber(2)
  set movement(StockMovement value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMovement() => $_has(1);
  @$pb.TagNumber(2)
  void clearMovement() => $_clearField(2);
  @$pb.TagNumber(2)
  StockMovement ensureMovement() => $_ensure(1);
}

class UpdateStockSettingsRequest extends $pb.GeneratedMessage {
  factory UpdateStockSettingsRequest({
    $core.String? productId,
    $core.bool? trackStock,
    $core.int? lowStockThreshold,
    $core.int? initialStock,
  }) {
    final result = UpdateStockSettingsRequest._();
    if (productId != null) result.productId = productId;
    if (trackStock != null) result.trackStock = trackStock;
    if (lowStockThreshold != null) result.lowStockThreshold = lowStockThreshold;
    if (initialStock != null) result.initialStock = initialStock;
    return result;
  }

  UpdateStockSettingsRequest._();

  factory UpdateStockSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockSettingsRequest()..mergeFromBuffer(data, registry);
  factory UpdateStockSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateStockSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateStockSettingsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aOB(2, _omitFieldNames ? '' : 'trackStock')
    ..aI(3, _omitFieldNames ? '' : 'lowStockThreshold')
    ..aI(4, _omitFieldNames ? '' : 'initialStock')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockSettingsRequest copyWith(
          void Function(UpdateStockSettingsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateStockSettingsRequest))
          as UpdateStockSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateStockSettingsRequest() / UpdateStockSettingsRequest.new instead')
  static UpdateStockSettingsRequest create() => UpdateStockSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateStockSettingsRequest._();
  @$core.override
  UpdateStockSettingsRequest createEmptyInstance() =>
      UpdateStockSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateStockSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateStockSettingsRequest>(
          UpdateStockSettingsRequest.$_createMessage);
  static UpdateStockSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get trackStock => $_getBF(1);
  @$pb.TagNumber(2)
  set trackStock($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTrackStock() => $_has(1);
  @$pb.TagNumber(2)
  void clearTrackStock() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get lowStockThreshold => $_getIZ(2);
  @$pb.TagNumber(3)
  set lowStockThreshold($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLowStockThreshold() => $_has(2);
  @$pb.TagNumber(3)
  void clearLowStockThreshold() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get initialStock => $_getIZ(3);
  @$pb.TagNumber(4)
  set initialStock($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasInitialStock() => $_has(3);
  @$pb.TagNumber(4)
  void clearInitialStock() => $_clearField(4);
}

class UpdateStockSettingsResponse extends $pb.GeneratedMessage {
  factory UpdateStockSettingsResponse({
    Product? product,
  }) {
    final result = UpdateStockSettingsResponse._();
    if (product != null) result.product = product;
    return result;
  }

  UpdateStockSettingsResponse._();

  factory UpdateStockSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockSettingsResponse()..mergeFromBuffer(data, registry);
  factory UpdateStockSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateStockSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateStockSettingsResponse.$_createMessage)
    ..aOM<Product>(1, _omitFieldNames ? '' : 'product',
        subBuilder: Product.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockSettingsResponse copyWith(
          void Function(UpdateStockSettingsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateStockSettingsResponse))
          as UpdateStockSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateStockSettingsResponse() / UpdateStockSettingsResponse.new instead')
  static UpdateStockSettingsResponse create() =>
      UpdateStockSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateStockSettingsResponse._();
  @$core.override
  UpdateStockSettingsResponse createEmptyInstance() =>
      UpdateStockSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateStockSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateStockSettingsResponse>(
          UpdateStockSettingsResponse.$_createMessage);
  static UpdateStockSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Product get product => $_getN(0);
  @$pb.TagNumber(1)
  set product(Product value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProduct() => $_has(0);
  @$pb.TagNumber(1)
  void clearProduct() => $_clearField(1);
  @$pb.TagNumber(1)
  Product ensureProduct() => $_ensure(0);
}

class ListStockMovementsRequest extends $pb.GeneratedMessage {
  factory ListStockMovementsRequest({
    $core.String? productId,
    $core.int? limit,
    $core.String? cursor,
  }) {
    final result = ListStockMovementsRequest._();
    if (productId != null) result.productId = productId;
    if (limit != null) result.limit = limit;
    if (cursor != null) result.cursor = cursor;
    return result;
  }

  ListStockMovementsRequest._();

  factory ListStockMovementsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListStockMovementsRequest()..mergeFromBuffer(data, registry);
  factory ListStockMovementsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListStockMovementsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListStockMovementsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListStockMovementsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aI(2, _omitFieldNames ? '' : 'limit')
    ..aOS(3, _omitFieldNames ? '' : 'cursor')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListStockMovementsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListStockMovementsRequest copyWith(
          void Function(ListStockMovementsRequest) updates) =>
      super.copyWith((message) => updates(message as ListStockMovementsRequest))
          as ListStockMovementsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListStockMovementsRequest() / ListStockMovementsRequest.new instead')
  static ListStockMovementsRequest create() => ListStockMovementsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListStockMovementsRequest._();
  @$core.override
  ListStockMovementsRequest createEmptyInstance() =>
      ListStockMovementsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListStockMovementsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListStockMovementsRequest>(
          ListStockMovementsRequest.$_createMessage);
  static ListStockMovementsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cursor => $_getSZ(2);
  @$pb.TagNumber(3)
  set cursor($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCursor() => $_has(2);
  @$pb.TagNumber(3)
  void clearCursor() => $_clearField(3);
}

class ListStockMovementsResponse extends $pb.GeneratedMessage {
  factory ListStockMovementsResponse({
    $core.Iterable<StockMovement>? movements,
    $core.String? nextCursor,
  }) {
    final result = ListStockMovementsResponse._();
    if (movements != null) result.movements.addAll(movements);
    if (nextCursor != null) result.nextCursor = nextCursor;
    return result;
  }

  ListStockMovementsResponse._();

  factory ListStockMovementsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListStockMovementsResponse()..mergeFromBuffer(data, registry);
  factory ListStockMovementsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListStockMovementsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListStockMovementsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListStockMovementsResponse.$_createMessage)
    ..pPM<StockMovement>(1, _omitFieldNames ? '' : 'movements',
        subBuilder: StockMovement.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'nextCursor')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListStockMovementsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListStockMovementsResponse copyWith(
          void Function(ListStockMovementsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListStockMovementsResponse))
          as ListStockMovementsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListStockMovementsResponse() / ListStockMovementsResponse.new instead')
  static ListStockMovementsResponse create() => ListStockMovementsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListStockMovementsResponse._();
  @$core.override
  ListStockMovementsResponse createEmptyInstance() =>
      ListStockMovementsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListStockMovementsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListStockMovementsResponse>(
          ListStockMovementsResponse.$_createMessage);
  static ListStockMovementsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<StockMovement> get movements => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextCursor => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextCursor($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextCursor() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextCursor() => $_clearField(2);
}

class ProductServiceApi {
  final $pb.RpcClient _client;

  ProductServiceApi(this._client);

  $async.Future<CreateProductResponse> createProduct(
          $pb.ClientContext? ctx, CreateProductRequest request) =>
      _client.invoke<CreateProductResponse>(ctx, 'ProductService',
          'CreateProduct', request, CreateProductResponse());
  $async.Future<ListProductsResponse> listProducts(
          $pb.ClientContext? ctx, ListProductsRequest request) =>
      _client.invoke<ListProductsResponse>(ctx, 'ProductService',
          'ListProducts', request, ListProductsResponse());
  $async.Future<UpdateProductResponse> updateProduct(
          $pb.ClientContext? ctx, UpdateProductRequest request) =>
      _client.invoke<UpdateProductResponse>(ctx, 'ProductService',
          'UpdateProduct', request, UpdateProductResponse());
  $async.Future<ArchiveProductResponse> archiveProduct(
          $pb.ClientContext? ctx, ArchiveProductRequest request) =>
      _client.invoke<ArchiveProductResponse>(ctx, 'ProductService',
          'ArchiveProduct', request, ArchiveProductResponse());
  $async.Future<RestoreProductResponse> restoreProduct(
          $pb.ClientContext? ctx, RestoreProductRequest request) =>
      _client.invoke<RestoreProductResponse>(ctx, 'ProductService',
          'RestoreProduct', request, RestoreProductResponse());
  $async.Future<ListProductCategoriesResponse> listProductCategories(
          $pb.ClientContext? ctx, ListProductCategoriesRequest request) =>
      _client.invoke<ListProductCategoriesResponse>(ctx, 'ProductService',
          'ListProductCategories', request, ListProductCategoriesResponse());
  $async.Future<CreateProductCategoryResponse> createProductCategory(
          $pb.ClientContext? ctx, CreateProductCategoryRequest request) =>
      _client.invoke<CreateProductCategoryResponse>(ctx, 'ProductService',
          'CreateProductCategory', request, CreateProductCategoryResponse());
  $async.Future<UpdateProductCategoryResponse> updateProductCategory(
          $pb.ClientContext? ctx, UpdateProductCategoryRequest request) =>
      _client.invoke<UpdateProductCategoryResponse>(ctx, 'ProductService',
          'UpdateProductCategory', request, UpdateProductCategoryResponse());
  $async.Future<PreviewDeleteProductCategoryResponse>
      previewDeleteProductCategory($pb.ClientContext? ctx,
              PreviewDeleteProductCategoryRequest request) =>
          _client.invoke<PreviewDeleteProductCategoryResponse>(
              ctx,
              'ProductService',
              'PreviewDeleteProductCategory',
              request,
              PreviewDeleteProductCategoryResponse());
  $async.Future<DeleteProductCategoryResponse> deleteProductCategory(
          $pb.ClientContext? ctx, DeleteProductCategoryRequest request) =>
      _client.invoke<DeleteProductCategoryResponse>(ctx, 'ProductService',
          'DeleteProductCategory', request, DeleteProductCategoryResponse());
  $async.Future<ReorderProductCategoriesResponse> reorderProductCategories(
          $pb.ClientContext? ctx, ReorderProductCategoriesRequest request) =>
      _client.invoke<ReorderProductCategoriesResponse>(
          ctx,
          'ProductService',
          'ReorderProductCategories',
          request,
          ReorderProductCategoriesResponse());
  $async.Future<AddStockResponse> addStock(
          $pb.ClientContext? ctx, AddStockRequest request) =>
      _client.invoke<AddStockResponse>(
          ctx, 'ProductService', 'AddStock', request, AddStockResponse());
  $async.Future<AdjustStockResponse> adjustStock(
          $pb.ClientContext? ctx, AdjustStockRequest request) =>
      _client.invoke<AdjustStockResponse>(
          ctx, 'ProductService', 'AdjustStock', request, AdjustStockResponse());
  $async.Future<UpdateStockSettingsResponse> updateStockSettings(
          $pb.ClientContext? ctx, UpdateStockSettingsRequest request) =>
      _client.invoke<UpdateStockSettingsResponse>(ctx, 'ProductService',
          'UpdateStockSettings', request, UpdateStockSettingsResponse());
  $async.Future<ListStockMovementsResponse> listStockMovements(
          $pb.ClientContext? ctx, ListStockMovementsRequest request) =>
      _client.invoke<ListStockMovementsResponse>(ctx, 'ProductService',
          'ListStockMovements', request, ListStockMovementsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
