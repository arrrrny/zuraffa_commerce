// dart format width=80
part of 'product_variant.dart';

// ignore_for_file: type=lint
typedef ProductVariantKey = ({String sellerId, String sku, String variantId});

final class ProductVariant
    implements ZorphyEntityBase<ProductVariantKey>, ZorphyBoundedWireEncodable {
  const ProductVariant.fromTrusted({
    required this.sellerId,
    required this.sku,
    required this.variantId,
    required this.name,
    required this.price,
    required this.stock,
  });

  final String sellerId;

  final String sku;

  final String variantId;

  final String name;

  final ZfaMoney price;

  final int stock;

  static const ProductVariantLenses lenses = ProductVariantLenses();

  static const ZorphyCompositeKeyDescriptor<ProductVariant, ProductVariantKey>
  descriptor = _ProductVariantDescriptor._();

  static const String sellerIdPointer = '/sellerId';

  static const String skuPointer = '/sku';

  static const String variantIdPointer = '/variantId';

  static const String namePointer = '/name';

  static const String pricePointer = '/price';

  static const String stockPointer = '/stock';

  ProductVariantCopyWith get copyWith => _ProductVariantCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductVariant &&
        this.sellerId == other.sellerId &&
        this.sku == other.sku &&
        this.variantId == other.variantId &&
        this.name == other.name &&
        this.price == other.price &&
        this.stock == other.stock;
  }

  @override
  int get hashCode =>
      Object.hashAll([sellerId, sku, variantId, name, price, stock]);

  @override
  String toString() =>
      'ProductVariant(sellerId: ${sellerId}, sku: ${sku}, variantId: ${variantId}, name: ${name}, price: ${price}, stock: ${stock})';

  ProductVariantKey get principalKey =>
      (sellerId: sellerId, sku: sku, variantId: variantId);

  static ZorphyBoundaryResult<ProductVariant> fromWire(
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
      return BoundaryErr<ProductVariant>(
        targetType: 'ProductVariant',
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
          'variantId',
          'name',
          'price',
          'stock',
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
    final Object? raw_variantId = rawMap['variantId'];
    final String? _variantId = _boundaryAs<String>(
      raw_variantId,
      variantIdPointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_price = rawMap['price'];
    ZfaMoney? _price;
    final map_price = _boundaryObject(raw_price, pricePointer, violations);
    if (map_price != null) {
      ZfaMoney.fromWire(
        map_price,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _price = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, pricePointer)),
      );
    }
    final Object? raw_stock = rawMap['stock'];
    final int? _stock = _boundaryAs<int>(raw_stock, stockPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductVariant>(
        targetType: 'ProductVariant',
        violations: violations,
      );
    }
    return BoundaryOk<ProductVariant>(
      ProductVariant.fromTrusted(
        sellerId: _sellerId!,
        sku: _sku!,
        variantId: _variantId!,
        name: _name!,
        price: _price!,
        stock: _stock!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductVariant',
      );
    }
    final map = <String, Object?>{};
    map['sellerId'] = this.sellerId;
    map['sku'] = this.sku;
    map['variantId'] = this.variantId;
    map['name'] = this.name;
    map['price'] = this.price.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['stock'] = this.stock;
    return map;
  }

  static ZorphyBoundaryResult<ProductVariant> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductVariant.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductVariant].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductVariant, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      sellerIdPointer => ZorphyLens<ProductVariant, Object?>(
        path: sellerIdPointer,
        get: (root) => root.sellerId,
        set: (root, value) => root.copyWith(sellerId: value as String),
      ),
      skuPointer => ZorphyLens<ProductVariant, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      variantIdPointer => ZorphyLens<ProductVariant, Object?>(
        path: variantIdPointer,
        get: (root) => root.variantId,
        set: (root, value) => root.copyWith(variantId: value as String),
      ),
      namePointer => ZorphyLens<ProductVariant, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      pricePointer => ZorphyLens<ProductVariant, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as ZfaMoney),
      ),
      stockPointer => ZorphyLens<ProductVariant, Object?>(
        path: stockPointer,
        get: (root) => root.stock,
        set: (root, value) => root.copyWith(stock: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductVariantCopyWith {
  ProductVariant call({
    String? sellerId,
    String? sku,
    String? variantId,
    String? name,
    ZfaMoney? price,
    int? stock,
  });
}

final class _ProductVariantCopyWith implements ProductVariantCopyWith {
  const _ProductVariantCopyWith(this._value);

  final ProductVariant _value;

  @override
  ProductVariant call({
    Object? sellerId,
    Object? sku,
    Object? variantId,
    Object? name,
    Object? price,
    Object? stock,
  }) {
    _value;
    return ProductVariant.fromTrusted(
      sellerId: sellerId == null ? _value.sellerId : sellerId as String,
      sku: sku == null ? _value.sku : sku as String,
      variantId: variantId == null ? _value.variantId : variantId as String,
      name: name == null ? _value.name : name as String,
      price: price == null ? _value.price : price as ZfaMoney,
      stock: stock == null ? _value.stock : stock as int,
    );
  }
}

final class ProductVariantPatch implements ZorphyPatch<ProductVariant> {
  ProductVariantPatch({
    PatchValue<String> sellerId = const PatchValue.unchanged(),
    PatchValue<String> sku = const PatchValue.unchanged(),
    PatchValue<String> variantId = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> price = const PatchValue.unchanged(),
    PatchValue<int> stock = const PatchValue.unchanged(),
  }) : sellerId = sellerId,
       sku = sku,
       variantId = variantId,
       name = name,
       price = price,
       stock = stock;

  final PatchValue<String> sellerId;

  final PatchValue<String> sku;

  final PatchValue<String> variantId;

  final PatchValue<String> name;

  final PatchValue<ZfaMoney> price;

  final PatchValue<int> stock;

  ProductVariantPatch withSellerId(String value) {
    return ProductVariantPatch(
      sellerId: PatchValue.set(value),
      sku: this.sku,
      variantId: this.variantId,
      name: this.name,
      price: this.price,
      stock: this.stock,
    );
  }

  ProductVariantPatch withSku(String value) {
    return ProductVariantPatch(
      sellerId: this.sellerId,
      sku: PatchValue.set(value),
      variantId: this.variantId,
      name: this.name,
      price: this.price,
      stock: this.stock,
    );
  }

  ProductVariantPatch withVariantId(String value) {
    return ProductVariantPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      variantId: PatchValue.set(value),
      name: this.name,
      price: this.price,
      stock: this.stock,
    );
  }

  ProductVariantPatch withName(String value) {
    return ProductVariantPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      variantId: this.variantId,
      name: PatchValue.set(value),
      price: this.price,
      stock: this.stock,
    );
  }

  ProductVariantPatch withPrice(ZfaMoney value) {
    return ProductVariantPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      variantId: this.variantId,
      name: this.name,
      price: PatchValue.set(value),
      stock: this.stock,
    );
  }

  ProductVariantPatch withStock(int value) {
    return ProductVariantPatch(
      sellerId: this.sellerId,
      sku: this.sku,
      variantId: this.variantId,
      name: this.name,
      price: this.price,
      stock: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return sellerId.isUnchanged &&
        sku.isUnchanged &&
        variantId.isUnchanged &&
        name.isUnchanged &&
        price.isUnchanged &&
        stock.isUnchanged;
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
            ? ProductVariant.sellerIdPointer
            : '${ProductVariant.sellerIdPointer}$pointer',
      );
    }
    for (final pointer in this.sku.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.skuPointer
            : '${ProductVariant.skuPointer}$pointer',
      );
    }
    for (final pointer in this.variantId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.variantIdPointer
            : '${ProductVariant.variantIdPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.namePointer
            : '${ProductVariant.namePointer}$pointer',
      );
    }
    for (final pointer in this.price.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.pricePointer
            : '${ProductVariant.pricePointer}$pointer',
      );
    }
    for (final pointer in this.stock.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.stockPointer
            : '${ProductVariant.stockPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProductVariant apply(covariant ProductVariant target) {
    if (isEmpty) return target;
    return target.copyWith(
      sellerId: this.sellerId.isUnchanged
          ? target.sellerId
          : this.sellerId.valueOrNull,
      sku: this.sku.isUnchanged ? target.sku : this.sku.valueOrNull,
      variantId: this.variantId.isUnchanged
          ? target.variantId
          : this.variantId.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      price: this.price.isUnchanged ? target.price : this.price.valueOrNull,
      stock: this.stock.isUnchanged ? target.stock : this.stock.valueOrNull,
    );
  }

  @override
  ProductVariantPatch compose(ZorphyPatch<ProductVariant> next) {
    if (next.isEmpty) return this;
    if (next is! ProductVariantPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductVariantPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductVariantPatch(
      sellerId: next.sellerId.isUnchanged ? this.sellerId : next.sellerId,
      sku: next.sku.isUnchanged ? this.sku : next.sku,
      variantId: next.variantId.isUnchanged ? this.variantId : next.variantId,
      name: next.name.isUnchanged ? this.name : next.name,
      price: next.price.isUnchanged ? this.price : next.price,
      stock: next.stock.isUnchanged ? this.stock : next.stock,
    );
  }

  @override
  ProductVariantPatch invert(ProductVariant before) {
    return ProductVariantPatch(
      sellerId: this.sellerId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sellerId),
      sku: this.sku.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sku),
      variantId: this.variantId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.variantId),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      price: this.price.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.price),
      stock: this.stock.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.stock),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.sellerId.isSet) wire['sellerId'] = this.sellerId.valueOrNull;
    if (this.sku.isSet) wire['sku'] = this.sku.valueOrNull;
    if (this.variantId.isSet) wire['variantId'] = this.variantId.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.price.isSet) wire['price'] = this.price.valueOrNull?.toWire();
    if (this.stock.isSet) wire['stock'] = this.stock.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProductVariant',
      'patchKind': 'ProductVariant',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductVariantPatch diff(
    ProductVariant previous,
    ProductVariant next,
  ) {
    if (identical(previous, next)) return ProductVariantPatch();
    final patch_sellerId = previous.sellerId != next.sellerId
        ? PatchValue<String>.set(next.sellerId)
        : const PatchValue<String>.unchanged();
    final patch_sku = previous.sku != next.sku
        ? PatchValue<String>.set(next.sku)
        : const PatchValue<String>.unchanged();
    final patch_variantId = previous.variantId != next.variantId
        ? PatchValue<String>.set(next.variantId)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_price = previous.price != next.price
        ? PatchValue<ZfaMoney>.set(next.price)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_stock = previous.stock != next.stock
        ? PatchValue<int>.set(next.stock)
        : const PatchValue<int>.unchanged();
    return ProductVariantPatch(
      sellerId: patch_sellerId,
      sku: patch_sku,
      variantId: patch_variantId,
      name: patch_name,
      price: patch_price,
      stock: patch_stock,
    );
  }

  static ZorphyBoundaryResult<ProductVariantPatch> fromWire(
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
    PatchValue<String>? variantIdValue;
    if (ops != null && ops.containsKey('variantId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['variantId'],
        '$prefix/variantId',
        violations,
      );
      variantIdValue = (() {
        final variantIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/variantId',
          violations,
        );
        return variantIdDecoded == null
            ? null
            : PatchValue<String>.set(variantIdDecoded);
      })();
    }
    PatchValue<String>? nameValue;
    if (ops != null && ops.containsKey('name')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['name'],
        '$prefix/name',
        violations,
      );
      nameValue = (() {
        final nameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/name',
          violations,
        );
        return nameDecoded == null ? null : PatchValue<String>.set(nameDecoded);
      })();
    }
    PatchValue<ZfaMoney>? priceValue;
    if (ops != null && ops.containsKey('price')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['price'],
        '$prefix/price',
        violations,
      );
      priceValue = (() {
        final priceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/price',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(map).fold<ZfaMoney?>((decoded) => decoded, (
                  error,
                ) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/price'),
                  );
                  return null;
                });
        })();
        return priceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(priceDecoded);
      })();
    }
    PatchValue<int>? stockValue;
    if (ops != null && ops.containsKey('stock')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['stock'],
        '$prefix/stock',
        violations,
      );
      stockValue = (() {
        final stockDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/stock',
          violations,
        );
        return stockDecoded == null ? null : PatchValue<int>.set(stockDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductVariantPatch>(
        targetType: 'ProductVariantPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductVariantPatch>(
      ProductVariantPatch(
        sellerId: sellerIdValue ?? const PatchValue<String>.unchanged(),
        sku: skuValue ?? const PatchValue<String>.unchanged(),
        variantId: variantIdValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        price: priceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        stock: stockValue ?? const PatchValue<int>.unchanged(),
      ),
    );
  }
}

class ProductVariantMockData {
  ProductVariantMockData._();

  static ProductVariant single({
    int seed = 0,
    int depth = 0,
    ProductVariantKey? key,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductVariantMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductVariant.fromTrusted(
      sellerId: key != null ? key.sellerId : 'sellerid-${seed}',
      sku: key != null ? key.sku : 'sku-${seed}',
      variantId: key != null ? key.variantId : 'variantid-${seed}',
      name: 'name-${seed}',
      price: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      stock: seed % 97 + 518,
    );
  }

  static ProductVariant? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductVariant> list({int count = 10}) {
    return List<ProductVariant>.generate(count, (index) => single(seed: index));
  }

  static ProductVariantPatch samplePatch() {
    var patch = ProductVariantPatch();
    patch = patch.withSellerId('sellerid-${0}');
    patch = patch.withSku('sku-${0}');
    patch = patch.withVariantId('variantid-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withStock(0 % 97 + 518);
    return patch;
  }
}

class ProductVariantWireFixtures {
  ProductVariantWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductVariantMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('sellerId'));
    maps.add(Map<String, Object?>.of(base)..['sellerId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('variantId'));
    maps.add(Map<String, Object?>.of(base)..['variantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..remove('stock'));
    maps.add(Map<String, Object?>.of(base)..['stock'] = 'not-an-int');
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ProductVariant] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductVariant.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductVariantLenses {
  const ProductVariantLenses();

  ZorphyLens<ProductVariant, String> get sellerId =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.sellerIdPointer,
        get: _getSellerId,
        set: _setSellerId,
      );

  static String _getSellerId(ProductVariant root) => root.sellerId;

  static ProductVariant _setSellerId(ProductVariant root, String value) =>
      root.copyWith(sellerId: value);

  ZorphyLens<ProductVariant, String> get sku =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String _getSku(ProductVariant root) => root.sku;

  static ProductVariant _setSku(ProductVariant root, String value) =>
      root.copyWith(sku: value);

  ZorphyLens<ProductVariant, String> get variantId =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.variantIdPointer,
        get: _getVariantId,
        set: _setVariantId,
      );

  static String _getVariantId(ProductVariant root) => root.variantId;

  static ProductVariant _setVariantId(ProductVariant root, String value) =>
      root.copyWith(variantId: value);

  ZorphyLens<ProductVariant, String> get name =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ProductVariant root) => root.name;

  static ProductVariant _setName(ProductVariant root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ProductVariant, ZfaMoney> get price =>
      const ZorphyLens<ProductVariant, ZfaMoney>(
        path: ProductVariant.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static ZfaMoney _getPrice(ProductVariant root) => root.price;

  static ProductVariant _setPrice(ProductVariant root, ZfaMoney value) =>
      root.copyWith(price: value);

  ZorphyLens<ProductVariant, int> get stock =>
      const ZorphyLens<ProductVariant, int>(
        path: ProductVariant.stockPointer,
        get: _getStock,
        set: _setStock,
      );

  static int _getStock(ProductVariant root) => root.stock;

  static ProductVariant _setStock(ProductVariant root, int value) =>
      root.copyWith(stock: value);
}

/// Typed field descriptors over [ProductVariant] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductVariantFields.all`.
abstract final class ProductVariantFields {
  static const ZorphyField<ProductVariant, String> sellerId =
      ZorphyField<ProductVariant, String>(
        name: 'sellerId',
        jsonKey: 'sellerId',
        pointer: ProductVariant.sellerIdPointer,
        get: _getSellerId,
        set: _setSellerId,
      );

  static const ZorphyField<ProductVariant, String> sku =
      ZorphyField<ProductVariant, String>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: ProductVariant.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<ProductVariant, String> variantId =
      ZorphyField<ProductVariant, String>(
        name: 'variantId',
        jsonKey: 'variantId',
        pointer: ProductVariant.variantIdPointer,
        get: _getVariantId,
        set: _setVariantId,
      );

  static const ZorphyField<ProductVariant, String> name =
      ZorphyField<ProductVariant, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductVariant.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductVariant, ZfaMoney> price =
      ZorphyField<ProductVariant, ZfaMoney>(
        name: 'price',
        jsonKey: 'price',
        pointer: ProductVariant.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<ProductVariant, int> stock =
      ZorphyField<ProductVariant, int>(
        name: 'stock',
        jsonKey: 'stock',
        pointer: ProductVariant.stockPointer,
        get: _getStock,
        set: _setStock,
      );

  static final List<ZorphyField<ProductVariant, Object?>> all =
      List.unmodifiable([
        sellerId.asObject,
        sku.asObject,
        variantId.asObject,
        name.asObject,
        price.asObject,
        stock.asObject,
      ]);

  static const ProductVariantKeyField key = ProductVariantKeyField();

  static String _getSellerId(ProductVariant root) => root.sellerId;

  static ProductVariant _setSellerId(ProductVariant root, String value) =>
      root.copyWith(sellerId: value);

  static String _getSku(ProductVariant root) => root.sku;

  static ProductVariant _setSku(ProductVariant root, String value) =>
      root.copyWith(sku: value);

  static String _getVariantId(ProductVariant root) => root.variantId;

  static ProductVariant _setVariantId(ProductVariant root, String value) =>
      root.copyWith(variantId: value);

  static String _getName(ProductVariant root) => root.name;

  static ProductVariant _setName(ProductVariant root, String value) =>
      root.copyWith(name: value);

  static ZfaMoney _getPrice(ProductVariant root) => root.price;

  static ProductVariant _setPrice(ProductVariant root, ZfaMoney value) =>
      root.copyWith(price: value);

  static int _getStock(ProductVariant root) => root.stock;

  static ProductVariant _setStock(ProductVariant root, int value) =>
      root.copyWith(stock: value);
}

/// The composite principal-key field of [ProductVariant]
/// (zorphy#997).
final class ProductVariantKeyField {
  const ProductVariantKeyField();

  ZorphyFilter<ProductVariant> equals({
    required String sellerId,
    required String sku,
    required String variantId,
  }) {
    return ZorphyAnd<ProductVariant>(<ZorphyFilter<ProductVariant>>[
      ProductVariantFields.sellerId.equals(sellerId),
      ProductVariantFields.sku.equals(sku),
      ProductVariantFields.variantId.equals(variantId),
    ]);
  }

  ZorphyFilter<ProductVariant> isIn(Iterable<ProductVariantKey> keys) {
    return ZorphyOr<ProductVariant>([
      for (final key in keys)
        equals(sellerId: key.sellerId, sku: key.sku, variantId: key.variantId),
    ]);
  }

  ZorphyKeySort<ProductVariant> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<ProductVariant>(
      components: [
        ProductVariantFields.sellerId.asObject,
        ProductVariantFields.sku.asObject,
        ProductVariantFields.variantId.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<ProductVariant> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<ProductVariant>(
      components: [
        ProductVariantFields.sellerId.asObject,
        ProductVariantFields.sku.asObject,
        ProductVariantFields.variantId.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [ProductVariant] (issue #251).
final class _ProductVariantDescriptor
    implements
        ZorphyCompositeKeyDescriptor<ProductVariant, ProductVariantKey>,
        ZorphyPatchWireDecodable<ProductVariant>,
        ZorphyKeyMapDigestible<ProductVariant>,
        ZorphyCompositeKeyDigestible<ProductVariant, ProductVariantKey> {
  const _ProductVariantDescriptor._();

  String get typeName {
    return 'ProductVariant';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ProductVariant, Object?>> get principalKeyFields {
    return [
      Field<ProductVariant, Object?>(
        'sellerId',
        (entity) => entity.sellerId,
        (entity, value) => entity.copyWith(sellerId: value as String),
      ),
      Field<ProductVariant, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      Field<ProductVariant, Object?>(
        'variantId',
        (entity) => entity.variantId,
        (entity, value) => entity.copyWith(variantId: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(ProductVariant entity) {
    return <String, Object?>{
      'sellerId': entity.sellerId,
      'sku': entity.sku,
      'variantId': entity.variantId,
    };
  }

  ZorphyBoundaryResult<void> validateKey(ProductVariant entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProductVariant',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProductVariant entity) {
    return _keySegment('sellerId', entity.sellerId) +
        _keySegment('sku', entity.sku) +
        _keySegment('variantId', entity.variantId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(ProductVariantKey key) {
    return _keySegment('sellerId', key.sellerId) +
        _keySegment('sku', key.sku) +
        _keySegment('variantId', key.variantId);
  }

  Object? keyComponent(ProductVariant entity, String field) {
    switch (field) {
      case 'sellerId':
        return entity.sellerId;
      case 'sku':
        return entity.sku;
      case 'variantId':
        return entity.variantId;
    }
    return null;
  }

  ZorphyBoundaryResult<ProductVariantKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['sellerId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ProductVariant.sellerIdPointer,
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
          path: ProductVariant.skuPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c2 = key['variantId'];
    if (c2 is! String) {
      violations.add(
        FieldViolation(
          path: ProductVariant.variantIdPointer,
          expected: 'String',
          actual: c2 == null ? 'null' : c2.runtimeType.toString(),
          code: c2 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProductVariant',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((
      sellerId: c0 as String,
      sku: c1 as String,
      variantId: c2 as String,
    ));
  }

  List<Field<ProductVariant, Object?>> get fields {
    return [
      Field<ProductVariant, Object?>(
        'sellerId',
        (entity) => entity.sellerId,
        (entity, value) => entity.copyWith(sellerId: value as String),
      ),
      Field<ProductVariant, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      Field<ProductVariant, Object?>(
        'variantId',
        (entity) => entity.variantId,
        (entity, value) => entity.copyWith(variantId: value as String),
      ),
      Field<ProductVariant, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<ProductVariant, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as ZfaMoney),
      ),
      Field<ProductVariant, Object?>(
        'stock',
        (entity) => entity.stock,
        (entity, value) => entity.copyWith(stock: value as int),
      ),
    ];
  }

  List<ZorphyIndex<ProductVariant>> get indexes {
    return const <ZorphyIndex<ProductVariant>>[];
  }

  ZorphyPatch<ProductVariant> diff(
    ProductVariant previous,
    ProductVariant next,
  ) {
    return ProductVariantPatch.diff(previous, next);
  }

  ProductVariant applyPatch(
    ProductVariant entity,
    ZorphyPatch<ProductVariant> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProductVariant entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductVariant> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductVariant.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProductVariant>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductVariantPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProductVariant>>>(
          (value) => BoundaryOk<ZorphyPatch<ProductVariant>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProductVariant>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('sellerId', value.sellerId) +
            _keySegment('sku', value.sku) +
            _keySegment('variantId', value.variantId),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<ProductVariant, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProductVariant> a,
    ZorphyPatch<ProductVariant> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ProductVariant> composePatches(
    ZorphyPatch<ProductVariant> base,
    ZorphyPatch<ProductVariant> next,
  ) {
    return base.compose(next);
  }
}
