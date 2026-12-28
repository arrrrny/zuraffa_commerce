// dart format width=80
part of 'store_product.dart';

// ignore_for_file: type=lint
typedef StoreProductKey = ({String sellerId, String sku});

final class StoreProduct
    implements ZorphyEntityBase<StoreProductKey>, ZorphyBoundedWireEncodable {
  const StoreProduct.fromTrusted({
    required this.sellerId,
    required this.sku,
    required this.handle,
    required this.title,
    required this.brand,
    required this.category,
    required this.isWishlisted,
  });

  final String sellerId;

  final String sku;

  final String handle;

  final String title;

  final String brand;

  final String category;

  final bool isWishlisted;

  static const StoreProductLenses lenses = StoreProductLenses();

  static const ZorphyCompositeKeyDescriptor<StoreProduct, StoreProductKey>
  descriptor = _StoreProductDescriptor._();

  static const String sellerIdPointer = '/sellerId';

  static const String skuPointer = '/sku';

  static const String handlePointer = '/handle';

  static const String titlePointer = '/title';

  static const String brandPointer = '/brand';

  static const String categoryPointer = '/category';

  static const String isWishlistedPointer = '/isWishlisted';

  StoreProductCopyWith get copyWith => _StoreProductCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StoreProduct &&
        this.sellerId == other.sellerId &&
        this.sku == other.sku &&
        this.handle == other.handle &&
        this.title == other.title &&
        this.brand == other.brand &&
        this.category == other.category &&
        this.isWishlisted == other.isWishlisted;
  }

  @override
  int get hashCode => Object.hashAll([
    sellerId,
    sku,
    handle,
    title,
    brand,
    category,
    isWishlisted,
  ]);

  @override
  String toString() =>
      'StoreProduct(sellerId: ${sellerId}, sku: ${sku}, handle: ${handle}, title: ${title}, brand: ${brand}, category: ${category}, isWishlisted: ${isWishlisted})';

  StoreProductKey get principalKey => (sellerId: sellerId, sku: sku);

  static ZorphyBoundaryResult<StoreProduct> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<StoreProduct>(
        targetType: 'StoreProduct',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'sellerId',
          'sku',
          'handle',
          'title',
          'brand',
          'category',
          'isWishlisted',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_sellerId = rawMap['sellerId'];
    final String? _sellerId = _boundaryAs<String>(
      raw_sellerId,
      sellerIdPointer,
      violations,
    );
    final Object? raw_sku = rawMap['sku'];
    final String? _sku = _boundaryAs<String>(raw_sku, skuPointer, violations);
    final Object? raw_handle = rawMap['handle'];
    final String? _handle = _boundaryAs<String>(
      raw_handle,
      handlePointer,
      violations,
    );
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_brand = rawMap['brand'];
    final String? _brand = _boundaryAs<String>(
      raw_brand,
      brandPointer,
      violations,
    );
    final Object? raw_category = rawMap['category'];
    final String? _category = _boundaryAs<String>(
      raw_category,
      categoryPointer,
      violations,
    );
    final Object? raw_isWishlisted = rawMap['isWishlisted'];
    final bool? _isWishlisted = _boundaryAs<bool>(
      raw_isWishlisted,
      isWishlistedPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<StoreProduct>(
        targetType: 'StoreProduct',
        violations: violations,
      );
    }
    return BoundaryOk<StoreProduct>(
      StoreProduct.fromTrusted(
        sellerId: _sellerId!,
        sku: _sku!,
        handle: _handle!,
        title: _title!,
        brand: _brand!,
        category: _category!,
        isWishlisted: _isWishlisted!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StoreProduct',
      );
    }
    final map = <String, Object?>{};
    map['sellerId'] = this.sellerId;
    map['sku'] = this.sku;
    map['handle'] = this.handle;
    map['title'] = this.title;
    map['brand'] = this.brand;
    map['category'] = this.category;
    map['isWishlisted'] = this.isWishlisted;
    return map;
  }

  static ZorphyBoundaryResult<StoreProduct> fromJson(
    Map<String, dynamic> json,
  ) {
    return StoreProduct.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StoreProduct].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StoreProduct, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      sellerIdPointer => ZorphyLens<StoreProduct, Object?>(
        path: sellerIdPointer,
        get: (root) => root.sellerId,
        set: (root, value) => root.copyWith(sellerId: value as String),
      ),
      skuPointer => ZorphyLens<StoreProduct, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      handlePointer => ZorphyLens<StoreProduct, Object?>(
        path: handlePointer,
        get: (root) => root.handle,
        set: (root, value) => root.copyWith(handle: value as String),
      ),
      titlePointer => ZorphyLens<StoreProduct, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      brandPointer => ZorphyLens<StoreProduct, Object?>(
        path: brandPointer,
        get: (root) => root.brand,
        set: (root, value) => root.copyWith(brand: value as String),
      ),
      categoryPointer => ZorphyLens<StoreProduct, Object?>(
        path: categoryPointer,
        get: (root) => root.category,
        set: (root, value) => root.copyWith(category: value as String),
      ),
      isWishlistedPointer => ZorphyLens<StoreProduct, Object?>(
        path: isWishlistedPointer,
        get: (root) => root.isWishlisted,
        set: (root, value) => root.copyWith(isWishlisted: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class StoreProductCopyWith {
  StoreProduct call({
    String? sellerId,
    String? sku,
    String? handle,
    String? title,
    String? brand,
    String? category,
    bool? isWishlisted,
  });
}

final class _StoreProductCopyWith implements StoreProductCopyWith {
  const _StoreProductCopyWith(this._value);

  final StoreProduct _value;

  @override
  StoreProduct call({
    Object? sellerId,
    Object? sku,
    Object? handle,
    Object? title,
    Object? brand,
    Object? category,
    Object? isWishlisted,
  }) {
    _value;
    return StoreProduct.fromTrusted(
      sellerId: sellerId == null ? _value.sellerId : sellerId as String,
      sku: sku == null ? _value.sku : sku as String,
      handle: handle == null ? _value.handle : handle as String,
      title: title == null ? _value.title : title as String,
      brand: brand == null ? _value.brand : brand as String,
      category: category == null ? _value.category : category as String,
      isWishlisted: isWishlisted == null
          ? _value.isWishlisted
          : isWishlisted as bool,
    );
  }
}

final class StoreProductPatch implements ZorphyPatch<StoreProduct> {
  StoreProductPatch({
    PatchValue<String> sellerId = const PatchValue.unchanged(),
    PatchValue<String> sku = const PatchValue.unchanged(),
    PatchValue<String> handle = const PatchValue.unchanged(),
    PatchValue<String> title = const PatchValue.unchanged(),
    PatchValue<String> brand = const PatchValue.unchanged(),
    PatchValue<String> category = const PatchValue.unchanged(),
    PatchValue<bool> isWishlisted = const PatchValue.unchanged(),
  }) : sellerId = sellerId,
       sku = sku,
       handle = handle,
       title = title,
       brand = brand,
       category = category,
       isWishlisted = isWishlisted;

  final PatchValue<String> sellerId;

  final PatchValue<String> sku;

  final PatchValue<String> handle;

  final PatchValue<String> title;

  final PatchValue<String> brand;

  final PatchValue<String> category;

  final PatchValue<bool> isWishlisted;

  StoreProductPatch withSellerId(String value) {
    return StoreProductPatch(
      sellerId: PatchValue.set(value),
      sku: this.sku,
      handle: this.handle,
      title: this.title,
      brand: this.brand,
      category: this.category,
      isWishlisted: this.isWishlisted,
    );
  }

  StoreProductPatch withSku(String value) {
    return StoreProductPatch(
      sellerId: this.sellerId,
      sku: PatchValue.set(value),
      handle: this.handle,
      title: this.title,
      brand: this.brand,
      category: this.category,
      isWishlisted: this.isWishlisted,
    );
  }

  StoreProductPatch withHandle(String value) {
    return StoreProductPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      handle: PatchValue.set(value),
      title: this.title,
      brand: this.brand,
      category: this.category,
      isWishlisted: this.isWishlisted,
    );
  }

  StoreProductPatch withTitle(String value) {
    return StoreProductPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      handle: this.handle,
      title: PatchValue.set(value),
      brand: this.brand,
      category: this.category,
      isWishlisted: this.isWishlisted,
    );
  }

  StoreProductPatch withBrand(String value) {
    return StoreProductPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      handle: this.handle,
      title: this.title,
      brand: PatchValue.set(value),
      category: this.category,
      isWishlisted: this.isWishlisted,
    );
  }

  StoreProductPatch withCategory(String value) {
    return StoreProductPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      handle: this.handle,
      title: this.title,
      brand: this.brand,
      category: PatchValue.set(value),
      isWishlisted: this.isWishlisted,
    );
  }

  StoreProductPatch withIsWishlisted(bool value) {
    return StoreProductPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      handle: this.handle,
      title: this.title,
      brand: this.brand,
      category: this.category,
      isWishlisted: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return sellerId.isUnchanged &&
        sku.isUnchanged &&
        handle.isUnchanged &&
        title.isUnchanged &&
        brand.isUnchanged &&
        category.isUnchanged &&
        isWishlisted.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.sellerId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StoreProduct.sellerIdPointer
            : '${StoreProduct.sellerIdPointer}$pointer',
      );
    }
    for (final pointer in this.sku.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StoreProduct.skuPointer
            : '${StoreProduct.skuPointer}$pointer',
      );
    }
    for (final pointer in this.handle.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StoreProduct.handlePointer
            : '${StoreProduct.handlePointer}$pointer',
      );
    }
    for (final pointer in this.title.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StoreProduct.titlePointer
            : '${StoreProduct.titlePointer}$pointer',
      );
    }
    for (final pointer in this.brand.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StoreProduct.brandPointer
            : '${StoreProduct.brandPointer}$pointer',
      );
    }
    for (final pointer in this.category.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StoreProduct.categoryPointer
            : '${StoreProduct.categoryPointer}$pointer',
      );
    }
    for (final pointer in this.isWishlisted.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StoreProduct.isWishlistedPointer
            : '${StoreProduct.isWishlistedPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  StoreProduct apply(covariant StoreProduct target) {
    if (isEmpty) return target;
    return target.copyWith(
      sellerId: this.sellerId.isUnchanged
          ? target.sellerId
          : this.sellerId.valueOrNull,
      sku: this.sku.isUnchanged ? target.sku : this.sku.valueOrNull,
      handle: this.handle.isUnchanged ? target.handle : this.handle.valueOrNull,
      title: this.title.isUnchanged ? target.title : this.title.valueOrNull,
      brand: this.brand.isUnchanged ? target.brand : this.brand.valueOrNull,
      category: this.category.isUnchanged
          ? target.category
          : this.category.valueOrNull,
      isWishlisted: this.isWishlisted.isUnchanged
          ? target.isWishlisted
          : this.isWishlisted.valueOrNull,
    );
  }

  @override
  StoreProductPatch compose(ZorphyPatch<StoreProduct> next) {
    if (next.isEmpty) return this;
    if (next is! StoreProductPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'StoreProductPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return StoreProductPatch(
      sellerId: next.sellerId.isUnchanged ? this.sellerId : next.sellerId,
      sku: next.sku.isUnchanged ? this.sku : next.sku,
      handle: next.handle.isUnchanged ? this.handle : next.handle,
      title: next.title.isUnchanged ? this.title : next.title,
      brand: next.brand.isUnchanged ? this.brand : next.brand,
      category: next.category.isUnchanged ? this.category : next.category,
      isWishlisted: next.isWishlisted.isUnchanged
          ? this.isWishlisted
          : next.isWishlisted,
    );
  }

  @override
  StoreProductPatch invert(StoreProduct before) {
    return StoreProductPatch(
      sellerId: this.sellerId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sellerId),
      sku: this.sku.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sku),
      handle: this.handle.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.handle),
      title: this.title.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.title),
      brand: this.brand.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.brand),
      category: this.category.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.category),
      isWishlisted: this.isWishlisted.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isWishlisted),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.sellerId.isSet) wire['sellerId'] = this.sellerId.valueOrNull;
    if (this.sku.isSet) wire['sku'] = this.sku.valueOrNull;
    if (this.handle.isSet) wire['handle'] = this.handle.valueOrNull;
    if (this.title.isSet) wire['title'] = this.title.valueOrNull;
    if (this.brand.isSet) wire['brand'] = this.brand.valueOrNull;
    if (this.category.isSet) wire['category'] = this.category.valueOrNull;
    if (this.isWishlisted.isSet)
      wire['isWishlisted'] = this.isWishlisted.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'StoreProduct',
      'patchKind': 'StoreProduct',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static StoreProductPatch diff(StoreProduct previous, StoreProduct next) {
    if (identical(previous, next)) return StoreProductPatch();
    final patch_sellerId = previous.sellerId != next.sellerId
        ? PatchValue<String>.set(next.sellerId)
        : const PatchValue<String>.unchanged();
    final patch_sku = previous.sku != next.sku
        ? PatchValue<String>.set(next.sku)
        : const PatchValue<String>.unchanged();
    final patch_handle = previous.handle != next.handle
        ? PatchValue<String>.set(next.handle)
        : const PatchValue<String>.unchanged();
    final patch_title = previous.title != next.title
        ? PatchValue<String>.set(next.title)
        : const PatchValue<String>.unchanged();
    final patch_brand = previous.brand != next.brand
        ? PatchValue<String>.set(next.brand)
        : const PatchValue<String>.unchanged();
    final patch_category = previous.category != next.category
        ? PatchValue<String>.set(next.category)
        : const PatchValue<String>.unchanged();
    final patch_isWishlisted = previous.isWishlisted != next.isWishlisted
        ? PatchValue<bool>.set(next.isWishlisted)
        : const PatchValue<bool>.unchanged();
    return StoreProductPatch(
      sellerId: patch_sellerId,
      sku: patch_sku,
      handle: patch_handle,
      title: patch_title,
      brand: patch_brand,
      category: patch_category,
      isWishlisted: patch_isWishlisted,
    );
  }

  static ZorphyBoundaryResult<StoreProductPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? sellerIdValue;
    if (ops != null && ops.containsKey('sellerId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sellerId'],
        '$prefix/sellerId',
        violations,
      );
      sellerIdValue = (() {
        final sellerIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sellerId',
          violations,
        );
        return sellerIdDecoded == null
            ? null
            : PatchValue<String>.set(sellerIdDecoded);
      })();
    }
    PatchValue<String>? skuValue;
    if (ops != null && ops.containsKey('sku')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sku'],
        '$prefix/sku',
        violations,
      );
      skuValue = (() {
        final skuDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sku',
          violations,
        );
        return skuDecoded == null ? null : PatchValue<String>.set(skuDecoded);
      })();
    }
    PatchValue<String>? handleValue;
    if (ops != null && ops.containsKey('handle')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['handle'],
        '$prefix/handle',
        violations,
      );
      handleValue = (() {
        final handleDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/handle',
          violations,
        );
        return handleDecoded == null
            ? null
            : PatchValue<String>.set(handleDecoded);
      })();
    }
    PatchValue<String>? titleValue;
    if (ops != null && ops.containsKey('title')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['title'],
        '$prefix/title',
        violations,
      );
      titleValue = (() {
        final titleDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/title',
          violations,
        );
        return titleDecoded == null
            ? null
            : PatchValue<String>.set(titleDecoded);
      })();
    }
    PatchValue<String>? brandValue;
    if (ops != null && ops.containsKey('brand')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['brand'],
        '$prefix/brand',
        violations,
      );
      brandValue = (() {
        final brandDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/brand',
          violations,
        );
        return brandDecoded == null
            ? null
            : PatchValue<String>.set(brandDecoded);
      })();
    }
    PatchValue<String>? categoryValue;
    if (ops != null && ops.containsKey('category')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['category'],
        '$prefix/category',
        violations,
      );
      categoryValue = (() {
        final categoryDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/category',
          violations,
        );
        return categoryDecoded == null
            ? null
            : PatchValue<String>.set(categoryDecoded);
      })();
    }
    PatchValue<bool>? isWishlistedValue;
    if (ops != null && ops.containsKey('isWishlisted')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isWishlisted'],
        '$prefix/isWishlisted',
        violations,
      );
      isWishlistedValue = (() {
        final isWishlistedDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isWishlisted',
          violations,
        );
        return isWishlistedDecoded == null
            ? null
            : PatchValue<bool>.set(isWishlistedDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<StoreProductPatch>(
        targetType: 'StoreProductPatch',
        violations: violations,
      );
    }
    return BoundaryOk<StoreProductPatch>(
      StoreProductPatch(
        sellerId: sellerIdValue ?? const PatchValue<String>.unchanged(),
        sku: skuValue ?? const PatchValue<String>.unchanged(),
        handle: handleValue ?? const PatchValue<String>.unchanged(),
        title: titleValue ?? const PatchValue<String>.unchanged(),
        brand: brandValue ?? const PatchValue<String>.unchanged(),
        category: categoryValue ?? const PatchValue<String>.unchanged(),
        isWishlisted: isWishlistedValue ?? const PatchValue<bool>.unchanged(),
      ),
    );
  }
}

class StoreProductMockData {
  StoreProductMockData._();

  static StoreProduct single({
    int seed = 0,
    int depth = 0,
    StoreProductKey? key,
  }) {
    return StoreProduct.fromTrusted(
      sellerId: key != null ? key.sellerId : 'sellerid-${seed}',
      sku: key != null ? key.sku : 'sku-${seed}',
      handle: 'handle-${seed}',
      title: 'title-${seed}',
      brand: 'brand-${seed}',
      category: 'category-${seed}',
      isWishlisted: seed.isEven,
    );
  }

  static StoreProduct? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StoreProduct> list({int count = 10}) {
    return List<StoreProduct>.generate(count, (index) => single(seed: index));
  }

  static StoreProductPatch samplePatch() {
    var patch = StoreProductPatch();
    patch = patch.withSellerId('sellerid-${0}');
    patch = patch.withSku('sku-${0}');
    patch = patch.withHandle('handle-${0}');
    patch = patch.withTitle('title-${0}');
    patch = patch.withBrand('brand-${0}');
    patch = patch.withCategory('category-${0}');
    patch = patch.withIsWishlisted(0.isEven);
    return patch;
  }
}

class StoreProductWireFixtures {
  StoreProductWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StoreProductMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('sellerId'));
    maps.add(Map<String, Object?>.of(base)..['sellerId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('handle'));
    maps.add(Map<String, Object?>.of(base)..['handle'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('title'));
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('brand'));
    maps.add(Map<String, Object?>.of(base)..['brand'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('category'));
    maps.add(Map<String, Object?>.of(base)..['category'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('isWishlisted'));
    maps.add(Map<String, Object?>.of(base)..['isWishlisted'] = 'not-a-bool');
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [StoreProduct] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StoreProduct.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StoreProductLenses {
  const StoreProductLenses();

  ZorphyLens<StoreProduct, String> get sellerId =>
      const ZorphyLens<StoreProduct, String>(
        path: StoreProduct.sellerIdPointer,
        get: _getSellerId,
        set: _setSellerId,
      );

  static String _getSellerId(StoreProduct root) => root.sellerId;

  static StoreProduct _setSellerId(StoreProduct root, String value) =>
      root.copyWith(sellerId: value);

  ZorphyLens<StoreProduct, String> get sku =>
      const ZorphyLens<StoreProduct, String>(
        path: StoreProduct.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String _getSku(StoreProduct root) => root.sku;

  static StoreProduct _setSku(StoreProduct root, String value) =>
      root.copyWith(sku: value);

  ZorphyLens<StoreProduct, String> get handle =>
      const ZorphyLens<StoreProduct, String>(
        path: StoreProduct.handlePointer,
        get: _getHandle,
        set: _setHandle,
      );

  static String _getHandle(StoreProduct root) => root.handle;

  static StoreProduct _setHandle(StoreProduct root, String value) =>
      root.copyWith(handle: value);

  ZorphyLens<StoreProduct, String> get title =>
      const ZorphyLens<StoreProduct, String>(
        path: StoreProduct.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(StoreProduct root) => root.title;

  static StoreProduct _setTitle(StoreProduct root, String value) =>
      root.copyWith(title: value);

  ZorphyLens<StoreProduct, String> get brand =>
      const ZorphyLens<StoreProduct, String>(
        path: StoreProduct.brandPointer,
        get: _getBrand,
        set: _setBrand,
      );

  static String _getBrand(StoreProduct root) => root.brand;

  static StoreProduct _setBrand(StoreProduct root, String value) =>
      root.copyWith(brand: value);

  ZorphyLens<StoreProduct, String> get category =>
      const ZorphyLens<StoreProduct, String>(
        path: StoreProduct.categoryPointer,
        get: _getCategory,
        set: _setCategory,
      );

  static String _getCategory(StoreProduct root) => root.category;

  static StoreProduct _setCategory(StoreProduct root, String value) =>
      root.copyWith(category: value);

  ZorphyLens<StoreProduct, bool> get isWishlisted =>
      const ZorphyLens<StoreProduct, bool>(
        path: StoreProduct.isWishlistedPointer,
        get: _getIsWishlisted,
        set: _setIsWishlisted,
      );

  static bool _getIsWishlisted(StoreProduct root) => root.isWishlisted;

  static StoreProduct _setIsWishlisted(StoreProduct root, bool value) =>
      root.copyWith(isWishlisted: value);
}

/// Typed field descriptors over [StoreProduct] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StoreProductFields.all`.
abstract final class StoreProductFields {
  static const ZorphyField<StoreProduct, String> sellerId =
      ZorphyField<StoreProduct, String>(
        name: 'sellerId',
        jsonKey: 'sellerId',
        pointer: StoreProduct.sellerIdPointer,
        get: _getSellerId,
        set: _setSellerId,
      );

  static const ZorphyField<StoreProduct, String> sku =
      ZorphyField<StoreProduct, String>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: StoreProduct.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<StoreProduct, String> handle =
      ZorphyField<StoreProduct, String>(
        name: 'handle',
        jsonKey: 'handle',
        pointer: StoreProduct.handlePointer,
        get: _getHandle,
        set: _setHandle,
      );

  static const ZorphyField<StoreProduct, String> title =
      ZorphyField<StoreProduct, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: StoreProduct.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<StoreProduct, String> brand =
      ZorphyField<StoreProduct, String>(
        name: 'brand',
        jsonKey: 'brand',
        pointer: StoreProduct.brandPointer,
        get: _getBrand,
        set: _setBrand,
      );

  static const ZorphyField<StoreProduct, String> category =
      ZorphyField<StoreProduct, String>(
        name: 'category',
        jsonKey: 'category',
        pointer: StoreProduct.categoryPointer,
        get: _getCategory,
        set: _setCategory,
      );

  static const ZorphyField<StoreProduct, bool> isWishlisted =
      ZorphyField<StoreProduct, bool>(
        name: 'isWishlisted',
        jsonKey: 'isWishlisted',
        pointer: StoreProduct.isWishlistedPointer,
        get: _getIsWishlisted,
        set: _setIsWishlisted,
      );

  static final List<ZorphyField<StoreProduct, Object?>> all = List.unmodifiable(
    [
      sellerId.asObject,
      sku.asObject,
      handle.asObject,
      title.asObject,
      brand.asObject,
      category.asObject,
      isWishlisted.asObject,
    ],
  );

  static const StoreProductKeyField key = StoreProductKeyField();

  static String _getSellerId(StoreProduct root) => root.sellerId;

  static StoreProduct _setSellerId(StoreProduct root, String value) =>
      root.copyWith(sellerId: value);

  static String _getSku(StoreProduct root) => root.sku;

  static StoreProduct _setSku(StoreProduct root, String value) =>
      root.copyWith(sku: value);

  static String _getHandle(StoreProduct root) => root.handle;

  static StoreProduct _setHandle(StoreProduct root, String value) =>
      root.copyWith(handle: value);

  static String _getTitle(StoreProduct root) => root.title;

  static StoreProduct _setTitle(StoreProduct root, String value) =>
      root.copyWith(title: value);

  static String _getBrand(StoreProduct root) => root.brand;

  static StoreProduct _setBrand(StoreProduct root, String value) =>
      root.copyWith(brand: value);

  static String _getCategory(StoreProduct root) => root.category;

  static StoreProduct _setCategory(StoreProduct root, String value) =>
      root.copyWith(category: value);

  static bool _getIsWishlisted(StoreProduct root) => root.isWishlisted;

  static StoreProduct _setIsWishlisted(StoreProduct root, bool value) =>
      root.copyWith(isWishlisted: value);
}

/// The composite principal-key field of [StoreProduct]
/// (zorphy#997).
final class StoreProductKeyField {
  const StoreProductKeyField();

  ZorphyFilter<StoreProduct> equals({
    required String sellerId,
    required String sku,
  }) {
    return ZorphyAnd<StoreProduct>(<ZorphyFilter<StoreProduct>>[
      StoreProductFields.sellerId.equals(sellerId),
      StoreProductFields.sku.equals(sku),
    ]);
  }

  ZorphyFilter<StoreProduct> isIn(Iterable<StoreProductKey> keys) {
    return ZorphyOr<StoreProduct>([
      for (final key in keys) equals(sellerId: key.sellerId, sku: key.sku),
    ]);
  }

  ZorphyKeySort<StoreProduct> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<StoreProduct>(
      components: [
        StoreProductFields.sellerId.asObject,
        StoreProductFields.sku.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<StoreProduct> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<StoreProduct>(
      components: [
        StoreProductFields.sellerId.asObject,
        StoreProductFields.sku.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [StoreProduct] (issue #251).
final class _StoreProductDescriptor
    implements
        ZorphyCompositeKeyDescriptor<StoreProduct, StoreProductKey>,
        ZorphyPatchWireDecodable<StoreProduct>,
        ZorphyKeyMapDigestible<StoreProduct>,
        ZorphyCompositeKeyDigestible<StoreProduct, StoreProductKey> {
  const _StoreProductDescriptor._();

  String get typeName {
    return 'StoreProduct';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<StoreProduct, Object?>> get principalKeyFields {
    return [
      Field<StoreProduct, Object?>(
        'sellerId',
        (entity) => entity.sellerId,
        (entity, value) => entity.copyWith(sellerId: value as String),
      ),
      Field<StoreProduct, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(StoreProduct entity) {
    return <String, Object?>{'sellerId': entity.sellerId, 'sku': entity.sku};
  }

  ZorphyBoundaryResult<void> validateKey(StoreProduct entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'StoreProduct',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(StoreProduct entity) {
    return _keySegment('sellerId', entity.sellerId) +
        _keySegment('sku', entity.sku);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(StoreProductKey key) {
    return _keySegment('sellerId', key.sellerId) + _keySegment('sku', key.sku);
  }

  Object? keyComponent(StoreProduct entity, String field) {
    switch (field) {
      case 'sellerId':
        return entity.sellerId;
      case 'sku':
        return entity.sku;
    }
    return null;
  }

  ZorphyBoundaryResult<StoreProductKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['sellerId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: StoreProduct.sellerIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['sku'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: StoreProduct.skuPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'StoreProduct',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((sellerId: c0 as String, sku: c1 as String));
  }

  List<Field<StoreProduct, Object?>> get fields {
    return [
      Field<StoreProduct, Object?>(
        'sellerId',
        (entity) => entity.sellerId,
        (entity, value) => entity.copyWith(sellerId: value as String),
      ),
      Field<StoreProduct, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      Field<StoreProduct, Object?>(
        'handle',
        (entity) => entity.handle,
        (entity, value) => entity.copyWith(handle: value as String),
      ),
      Field<StoreProduct, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String),
      ),
      Field<StoreProduct, Object?>(
        'brand',
        (entity) => entity.brand,
        (entity, value) => entity.copyWith(brand: value as String),
      ),
      Field<StoreProduct, Object?>(
        'category',
        (entity) => entity.category,
        (entity, value) => entity.copyWith(category: value as String),
      ),
      Field<StoreProduct, Object?>(
        'isWishlisted',
        (entity) => entity.isWishlisted,
        (entity, value) => entity.copyWith(isWishlisted: value as bool),
      ),
    ];
  }

  List<ZorphyIndex<StoreProduct>> get indexes {
    return const <ZorphyIndex<StoreProduct>>[];
  }

  ZorphyPatch<StoreProduct> diff(StoreProduct previous, StoreProduct next) {
    return StoreProductPatch.diff(previous, next);
  }

  StoreProduct applyPatch(
    StoreProduct entity,
    ZorphyPatch<StoreProduct> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(StoreProduct entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StoreProduct> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StoreProduct.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<StoreProduct>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return StoreProductPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<StoreProduct>>>(
          (value) => BoundaryOk<ZorphyPatch<StoreProduct>>(value),
          (error) => BoundaryErr<ZorphyPatch<StoreProduct>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('sellerId', value.sellerId) + _keySegment('sku', value.sku),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<StoreProduct, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<StoreProduct> a,
    ZorphyPatch<StoreProduct> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<StoreProduct> composePatches(
    ZorphyPatch<StoreProduct> base,
    ZorphyPatch<StoreProduct> next,
  ) {
    return base.compose(next);
  }
}
