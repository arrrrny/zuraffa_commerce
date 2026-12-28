// dart format width=80
part of 'cart_line.dart';

// ignore_for_file: type=lint
typedef CartLineKey = ({String cartId, String variantKey});

final class CartLine
    implements ZorphyEntityBase<CartLineKey>, ZorphyBoundedWireEncodable {
  const CartLine.fromTrusted({
    required this.cartId,
    required this.variantKey,
    required this.quantity,
    required this.unitPrice,
  });

  final String cartId;

  final String variantKey;

  final int quantity;

  final ZfaMoney unitPrice;

  static const CartLineLenses lenses = CartLineLenses();

  static const ZorphyCompositeKeyDescriptor<CartLine, CartLineKey> descriptor =
      _CartLineDescriptor._();

  static const String cartIdPointer = '/cartId';

  static const String variantKeyPointer = '/variantKey';

  static const String quantityPointer = '/quantity';

  static const String unitPricePointer = '/unitPrice';

  CartLineCopyWith get copyWith => _CartLineCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartLine &&
        this.cartId == other.cartId &&
        this.variantKey == other.variantKey &&
        this.quantity == other.quantity &&
        this.unitPrice == other.unitPrice;
  }

  @override
  int get hashCode => Object.hashAll([cartId, variantKey, quantity, unitPrice]);

  @override
  String toString() =>
      'CartLine(cartId: ${cartId}, variantKey: ${variantKey}, quantity: ${quantity}, unitPrice: ${unitPrice})';

  CartLineKey get principalKey => (cartId: cartId, variantKey: variantKey);

  static ZorphyBoundaryResult<CartLine> fromWire(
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
      return BoundaryErr<CartLine>(
        targetType: 'CartLine',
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
          'cartId',
          'variantKey',
          'quantity',
          'unitPrice',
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
    final Object? raw_cartId = rawMap['cartId'];
    final String? _cartId = _boundaryAs<String>(
      raw_cartId,
      cartIdPointer,
      violations,
    );
    final Object? raw_variantKey = rawMap['variantKey'];
    final String? _variantKey = _boundaryAs<String>(
      raw_variantKey,
      variantKeyPointer,
      violations,
    );
    final Object? raw_quantity = rawMap['quantity'];
    final int? _quantity = _boundaryAs<int>(
      raw_quantity,
      quantityPointer,
      violations,
    );
    final Object? raw_unitPrice = rawMap['unitPrice'];
    ZfaMoney? _unitPrice;
    final map_unitPrice = _boundaryObject(
      raw_unitPrice,
      unitPricePointer,
      violations,
    );
    if (map_unitPrice != null) {
      ZfaMoney.fromWire(
        map_unitPrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _unitPrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, unitPricePointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CartLine>(
        targetType: 'CartLine',
        violations: violations,
      );
    }
    return BoundaryOk<CartLine>(
      CartLine.fromTrusted(
        cartId: _cartId!,
        variantKey: _variantKey!,
        quantity: _quantity!,
        unitPrice: _unitPrice!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CartLine',
      );
    }
    final map = <String, Object?>{};
    map['cartId'] = this.cartId;
    map['variantKey'] = this.variantKey;
    map['quantity'] = this.quantity;
    map['unitPrice'] = this.unitPrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CartLine> fromJson(Map<String, dynamic> json) {
    return CartLine.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CartLine].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CartLine, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cartIdPointer => ZorphyLens<CartLine, Object?>(
        path: cartIdPointer,
        get: (root) => root.cartId,
        set: (root, value) => root.copyWith(cartId: value as String),
      ),
      variantKeyPointer => ZorphyLens<CartLine, Object?>(
        path: variantKeyPointer,
        get: (root) => root.variantKey,
        set: (root, value) => root.copyWith(variantKey: value as String),
      ),
      quantityPointer => ZorphyLens<CartLine, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      unitPricePointer => ZorphyLens<CartLine, Object?>(
        path: unitPricePointer,
        get: (root) => root.unitPrice,
        set: (root, value) => root.copyWith(unitPrice: value as ZfaMoney),
      ),
      _ => null,
    };
  }
}

abstract interface class CartLineCopyWith {
  CartLine call({
    String? cartId,
    String? variantKey,
    int? quantity,
    ZfaMoney? unitPrice,
  });
}

final class _CartLineCopyWith implements CartLineCopyWith {
  const _CartLineCopyWith(this._value);

  final CartLine _value;

  @override
  CartLine call({
    Object? cartId,
    Object? variantKey,
    Object? quantity,
    Object? unitPrice,
  }) {
    _value;
    return CartLine.fromTrusted(
      cartId: cartId == null ? _value.cartId : cartId as String,
      variantKey: variantKey == null ? _value.variantKey : variantKey as String,
      quantity: quantity == null ? _value.quantity : quantity as int,
      unitPrice: unitPrice == null ? _value.unitPrice : unitPrice as ZfaMoney,
    );
  }
}

final class CartLinePatch implements ZorphyPatch<CartLine> {
  CartLinePatch({
    PatchValue<String> cartId = const PatchValue.unchanged(),
    PatchValue<String> variantKey = const PatchValue.unchanged(),
    PatchValue<int> quantity = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> unitPrice = const PatchValue.unchanged(),
  }) : cartId = cartId,
       variantKey = variantKey,
       quantity = quantity,
       unitPrice = unitPrice;

  final PatchValue<String> cartId;

  final PatchValue<String> variantKey;

  final PatchValue<int> quantity;

  final PatchValue<ZfaMoney> unitPrice;

  CartLinePatch withCartId(String value) {
    return CartLinePatch(
      cartId: PatchValue.set(value),
      variantKey: this.variantKey,
      quantity: this.quantity,
      unitPrice: this.unitPrice,
    );
  }

  CartLinePatch withVariantKey(String value) {
    return CartLinePatch(
      cartId: this.cartId,
      variantKey: PatchValue.set(value),
      quantity: this.quantity,
      unitPrice: this.unitPrice,
    );
  }

  CartLinePatch withQuantity(int value) {
    return CartLinePatch(
      cartId: this.cartId,
      variantKey: this.variantKey,
      quantity: PatchValue.set(value),
      unitPrice: this.unitPrice,
    );
  }

  CartLinePatch withUnitPrice(ZfaMoney value) {
    return CartLinePatch(
      cartId: this.cartId,
      variantKey: this.variantKey,
      quantity: this.quantity,
      unitPrice: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return cartId.isUnchanged &&
        variantKey.isUnchanged &&
        quantity.isUnchanged &&
        unitPrice.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.cartId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartLine.cartIdPointer
            : '${CartLine.cartIdPointer}$pointer',
      );
    }
    for (final pointer in this.variantKey.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartLine.variantKeyPointer
            : '${CartLine.variantKeyPointer}$pointer',
      );
    }
    for (final pointer in this.quantity.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartLine.quantityPointer
            : '${CartLine.quantityPointer}$pointer',
      );
    }
    for (final pointer in this.unitPrice.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartLine.unitPricePointer
            : '${CartLine.unitPricePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CartLine apply(covariant CartLine target) {
    if (isEmpty) return target;
    return target.copyWith(
      cartId: this.cartId.isUnchanged ? target.cartId : this.cartId.valueOrNull,
      variantKey: this.variantKey.isUnchanged
          ? target.variantKey
          : this.variantKey.valueOrNull,
      quantity: this.quantity.isUnchanged
          ? target.quantity
          : this.quantity.valueOrNull,
      unitPrice: this.unitPrice.isUnchanged
          ? target.unitPrice
          : this.unitPrice.valueOrNull,
    );
  }

  @override
  CartLinePatch compose(ZorphyPatch<CartLine> next) {
    if (next.isEmpty) return this;
    if (next is! CartLinePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CartLinePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CartLinePatch(
      cartId: next.cartId.isUnchanged ? this.cartId : next.cartId,
      variantKey: next.variantKey.isUnchanged
          ? this.variantKey
          : next.variantKey,
      quantity: next.quantity.isUnchanged ? this.quantity : next.quantity,
      unitPrice: next.unitPrice.isUnchanged ? this.unitPrice : next.unitPrice,
    );
  }

  @override
  CartLinePatch invert(CartLine before) {
    return CartLinePatch(
      cartId: this.cartId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.cartId),
      variantKey: this.variantKey.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.variantKey),
      quantity: this.quantity.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.quantity),
      unitPrice: this.unitPrice.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.unitPrice),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.cartId.isSet) wire['cartId'] = this.cartId.valueOrNull;
    if (this.variantKey.isSet) wire['variantKey'] = this.variantKey.valueOrNull;
    if (this.quantity.isSet) wire['quantity'] = this.quantity.valueOrNull;
    if (this.unitPrice.isSet)
      wire['unitPrice'] = this.unitPrice.valueOrNull?.toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CartLine',
      'patchKind': 'CartLine',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CartLinePatch diff(CartLine previous, CartLine next) {
    if (identical(previous, next)) return CartLinePatch();
    final patch_cartId = previous.cartId != next.cartId
        ? PatchValue<String>.set(next.cartId)
        : const PatchValue<String>.unchanged();
    final patch_variantKey = previous.variantKey != next.variantKey
        ? PatchValue<String>.set(next.variantKey)
        : const PatchValue<String>.unchanged();
    final patch_quantity = previous.quantity != next.quantity
        ? PatchValue<int>.set(next.quantity)
        : const PatchValue<int>.unchanged();
    final patch_unitPrice = previous.unitPrice != next.unitPrice
        ? PatchValue<ZfaMoney>.set(next.unitPrice)
        : const PatchValue<ZfaMoney>.unchanged();
    return CartLinePatch(
      cartId: patch_cartId,
      variantKey: patch_variantKey,
      quantity: patch_quantity,
      unitPrice: patch_unitPrice,
    );
  }

  static ZorphyBoundaryResult<CartLinePatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? cartIdValue;
    if (ops != null && ops.containsKey('cartId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['cartId'],
        '$prefix/cartId',
        violations,
      );
      cartIdValue = (() {
        final cartIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/cartId',
          violations,
        );
        return cartIdDecoded == null
            ? null
            : PatchValue<String>.set(cartIdDecoded);
      })();
    }
    PatchValue<String>? variantKeyValue;
    if (ops != null && ops.containsKey('variantKey')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['variantKey'],
        '$prefix/variantKey',
        violations,
      );
      variantKeyValue = (() {
        final variantKeyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/variantKey',
          violations,
        );
        return variantKeyDecoded == null
            ? null
            : PatchValue<String>.set(variantKeyDecoded);
      })();
    }
    PatchValue<int>? quantityValue;
    if (ops != null && ops.containsKey('quantity')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['quantity'],
        '$prefix/quantity',
        violations,
      );
      quantityValue = (() {
        final quantityDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/quantity',
          violations,
        );
        return quantityDecoded == null
            ? null
            : PatchValue<int>.set(quantityDecoded);
      })();
    }
    PatchValue<ZfaMoney>? unitPriceValue;
    if (ops != null && ops.containsKey('unitPrice')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['unitPrice'],
        '$prefix/unitPrice',
        violations,
      );
      unitPriceValue = (() {
        final unitPriceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/unitPrice',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(map)
                    .fold<ZfaMoney?>((decoded) => decoded, (error) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(
                          error.violations,
                          '$prefix/unitPrice',
                        ),
                      );
                      return null;
                    });
        })();
        return unitPriceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(unitPriceDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CartLinePatch>(
        targetType: 'CartLinePatch',
        violations: violations,
      );
    }
    return BoundaryOk<CartLinePatch>(
      CartLinePatch(
        cartId: cartIdValue ?? const PatchValue<String>.unchanged(),
        variantKey: variantKeyValue ?? const PatchValue<String>.unchanged(),
        quantity: quantityValue ?? const PatchValue<int>.unchanged(),
        unitPrice: unitPriceValue ?? const PatchValue<ZfaMoney>.unchanged(),
      ),
    );
  }
}

class CartLineMockData {
  CartLineMockData._();

  static CartLine single({int seed = 0, int depth = 0, CartLineKey? key}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CartLineMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CartLine.fromTrusted(
      cartId: key != null ? key.cartId : 'cartid-${seed}',
      variantKey: key != null ? key.variantKey : 'variantkey-${seed}',
      quantity: seed % 97 + 555,
      unitPrice: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static CartLine? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CartLine> list({int count = 10}) {
    return List<CartLine>.generate(count, (index) => single(seed: index));
  }

  static CartLinePatch samplePatch() {
    var patch = CartLinePatch();
    patch = patch.withCartId('cartid-${0}');
    patch = patch.withVariantKey('variantkey-${0}');
    patch = patch.withQuantity(0 % 97 + 555);
    return patch;
  }
}

class CartLineWireFixtures {
  CartLineWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CartLineMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('cartId'));
    maps.add(Map<String, Object?>.of(base)..['cartId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('variantKey'));
    maps.add(Map<String, Object?>.of(base)..['variantKey'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('quantity'));
    maps.add(Map<String, Object?>.of(base)..['quantity'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('unitPrice'));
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

/// Typed lenses over [CartLine] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CartLine.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CartLineLenses {
  const CartLineLenses();

  ZorphyLens<CartLine, String> get cartId => const ZorphyLens<CartLine, String>(
    path: CartLine.cartIdPointer,
    get: _getCartId,
    set: _setCartId,
  );

  static String _getCartId(CartLine root) => root.cartId;

  static CartLine _setCartId(CartLine root, String value) =>
      root.copyWith(cartId: value);

  ZorphyLens<CartLine, String> get variantKey =>
      const ZorphyLens<CartLine, String>(
        path: CartLine.variantKeyPointer,
        get: _getVariantKey,
        set: _setVariantKey,
      );

  static String _getVariantKey(CartLine root) => root.variantKey;

  static CartLine _setVariantKey(CartLine root, String value) =>
      root.copyWith(variantKey: value);

  ZorphyLens<CartLine, int> get quantity => const ZorphyLens<CartLine, int>(
    path: CartLine.quantityPointer,
    get: _getQuantity,
    set: _setQuantity,
  );

  static int _getQuantity(CartLine root) => root.quantity;

  static CartLine _setQuantity(CartLine root, int value) =>
      root.copyWith(quantity: value);

  ZorphyLens<CartLine, ZfaMoney> get unitPrice =>
      const ZorphyLens<CartLine, ZfaMoney>(
        path: CartLine.unitPricePointer,
        get: _getUnitPrice,
        set: _setUnitPrice,
      );

  static ZfaMoney _getUnitPrice(CartLine root) => root.unitPrice;

  static CartLine _setUnitPrice(CartLine root, ZfaMoney value) =>
      root.copyWith(unitPrice: value);
}

/// Typed field descriptors over [CartLine] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CartLineFields.all`.
abstract final class CartLineFields {
  static const ZorphyField<CartLine, String> cartId =
      ZorphyField<CartLine, String>(
        name: 'cartId',
        jsonKey: 'cartId',
        pointer: CartLine.cartIdPointer,
        get: _getCartId,
        set: _setCartId,
      );

  static const ZorphyField<CartLine, String> variantKey =
      ZorphyField<CartLine, String>(
        name: 'variantKey',
        jsonKey: 'variantKey',
        pointer: CartLine.variantKeyPointer,
        get: _getVariantKey,
        set: _setVariantKey,
      );

  static const ZorphyField<CartLine, int> quantity = ZorphyField<CartLine, int>(
    name: 'quantity',
    jsonKey: 'quantity',
    pointer: CartLine.quantityPointer,
    get: _getQuantity,
    set: _setQuantity,
  );

  static const ZorphyField<CartLine, ZfaMoney> unitPrice =
      ZorphyField<CartLine, ZfaMoney>(
        name: 'unitPrice',
        jsonKey: 'unitPrice',
        pointer: CartLine.unitPricePointer,
        get: _getUnitPrice,
        set: _setUnitPrice,
      );

  static final List<ZorphyField<CartLine, Object?>> all = List.unmodifiable([
    cartId.asObject,
    variantKey.asObject,
    quantity.asObject,
    unitPrice.asObject,
  ]);

  static const CartLineKeyField key = CartLineKeyField();

  static String _getCartId(CartLine root) => root.cartId;

  static CartLine _setCartId(CartLine root, String value) =>
      root.copyWith(cartId: value);

  static String _getVariantKey(CartLine root) => root.variantKey;

  static CartLine _setVariantKey(CartLine root, String value) =>
      root.copyWith(variantKey: value);

  static int _getQuantity(CartLine root) => root.quantity;

  static CartLine _setQuantity(CartLine root, int value) =>
      root.copyWith(quantity: value);

  static ZfaMoney _getUnitPrice(CartLine root) => root.unitPrice;

  static CartLine _setUnitPrice(CartLine root, ZfaMoney value) =>
      root.copyWith(unitPrice: value);
}

/// The composite principal-key field of [CartLine]
/// (zorphy#997).
final class CartLineKeyField {
  const CartLineKeyField();

  ZorphyFilter<CartLine> equals({
    required String cartId,
    required String variantKey,
  }) {
    return ZorphyAnd<CartLine>(<ZorphyFilter<CartLine>>[
      CartLineFields.cartId.equals(cartId),
      CartLineFields.variantKey.equals(variantKey),
    ]);
  }

  ZorphyFilter<CartLine> isIn(Iterable<CartLineKey> keys) {
    return ZorphyOr<CartLine>([
      for (final key in keys)
        equals(cartId: key.cartId, variantKey: key.variantKey),
    ]);
  }

  ZorphyKeySort<CartLine> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<CartLine>(
      components: [
        CartLineFields.cartId.asObject,
        CartLineFields.variantKey.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<CartLine> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<CartLine>(
      components: [
        CartLineFields.cartId.asObject,
        CartLineFields.variantKey.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [CartLine] (issue #251).
final class _CartLineDescriptor
    implements
        ZorphyCompositeKeyDescriptor<CartLine, CartLineKey>,
        ZorphyPatchWireDecodable<CartLine>,
        ZorphyKeyMapDigestible<CartLine>,
        ZorphyCompositeKeyDigestible<CartLine, CartLineKey> {
  const _CartLineDescriptor._();

  String get typeName {
    return 'CartLine';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<CartLine, Object?>> get principalKeyFields {
    return [
      Field<CartLine, Object?>(
        'cartId',
        (entity) => entity.cartId,
        (entity, value) => entity.copyWith(cartId: value as String),
      ),
      Field<CartLine, Object?>(
        'variantKey',
        (entity) => entity.variantKey,
        (entity, value) => entity.copyWith(variantKey: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(CartLine entity) {
    return <String, Object?>{
      'cartId': entity.cartId,
      'variantKey': entity.variantKey,
    };
  }

  ZorphyBoundaryResult<void> validateKey(CartLine entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CartLine',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CartLine entity) {
    return _keySegment('cartId', entity.cartId) +
        _keySegment('variantKey', entity.variantKey);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(CartLineKey key) {
    return _keySegment('cartId', key.cartId) +
        _keySegment('variantKey', key.variantKey);
  }

  Object? keyComponent(CartLine entity, String field) {
    switch (field) {
      case 'cartId':
        return entity.cartId;
      case 'variantKey':
        return entity.variantKey;
    }
    return null;
  }

  ZorphyBoundaryResult<CartLineKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['cartId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: CartLine.cartIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['variantKey'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: CartLine.variantKeyPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CartLine',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((cartId: c0 as String, variantKey: c1 as String));
  }

  List<Field<CartLine, Object?>> get fields {
    return [
      Field<CartLine, Object?>(
        'cartId',
        (entity) => entity.cartId,
        (entity, value) => entity.copyWith(cartId: value as String),
      ),
      Field<CartLine, Object?>(
        'variantKey',
        (entity) => entity.variantKey,
        (entity, value) => entity.copyWith(variantKey: value as String),
      ),
      Field<CartLine, Object?>(
        'quantity',
        (entity) => entity.quantity,
        (entity, value) => entity.copyWith(quantity: value as int),
      ),
      Field<CartLine, Object?>(
        'unitPrice',
        (entity) => entity.unitPrice,
        (entity, value) => entity.copyWith(unitPrice: value as ZfaMoney),
      ),
    ];
  }

  List<ZorphyIndex<CartLine>> get indexes {
    return const <ZorphyIndex<CartLine>>[];
  }

  ZorphyPatch<CartLine> diff(CartLine previous, CartLine next) {
    return CartLinePatch.diff(previous, next);
  }

  CartLine applyPatch(CartLine entity, ZorphyPatch<CartLine> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CartLine entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CartLine> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CartLine.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CartLine>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CartLinePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CartLine>>>(
          (value) => BoundaryOk<ZorphyPatch<CartLine>>(value),
          (error) => BoundaryErr<ZorphyPatch<CartLine>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('cartId', value.cartId) +
            _keySegment('variantKey', value.variantKey),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<CartLine, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CartLine> a,
    ZorphyPatch<CartLine> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<CartLine> composePatches(
    ZorphyPatch<CartLine> base,
    ZorphyPatch<CartLine> next,
  ) {
    return base.compose(next);
  }
}
