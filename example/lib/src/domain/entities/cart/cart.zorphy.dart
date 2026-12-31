// dart format width=80
part of 'cart.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Cart
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Cart.fromTrusted({
    required this.cartId,
    required this.tenantId,
    required this.marketCode,
    this.appliedPromo,
    required this.locked,
  });

  final String cartId;

  final String tenantId;

  final String marketCode;

  final String? appliedPromo;

  final bool locked;

  static const CartLenses lenses = CartLenses();

  static const ZorphySingleKeyDescriptor<Cart> descriptor = _CartDescriptor._();

  static const String cartIdPointer = '/cartId';

  static const String tenantIdPointer = '/tenantId';

  static const String marketCodePointer = '/marketCode';

  static const String appliedPromoPointer = '/appliedPromo';

  static const String lockedPointer = '/locked';

  CartCopyWith get copyWith => _CartCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Cart &&
        this.cartId == other.cartId &&
        this.tenantId == other.tenantId &&
        this.marketCode == other.marketCode &&
        this.appliedPromo == other.appliedPromo &&
        this.locked == other.locked;
  }

  @override
  int get hashCode =>
      Object.hashAll([cartId, tenantId, marketCode, appliedPromo, locked]);

  @override
  String toString() =>
      'Cart(cartId: ${cartId}, tenantId: ${tenantId}, marketCode: ${marketCode}, appliedPromo: ${appliedPromo}, locked: ${locked})';

  String get principalKey => cartId;

  static ZorphyBoundaryResult<Cart> fromWire(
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
      return BoundaryErr<Cart>(
        targetType: 'Cart',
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
          'tenantId',
          'marketCode',
          'appliedPromo',
          'locked',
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
    final Object? raw_tenantId = rawMap['tenantId'];
    final String? _tenantId = _boundaryAs<String>(
      raw_tenantId,
      tenantIdPointer,
      violations,
    );
    final Object? raw_marketCode = rawMap['marketCode'];
    final String? _marketCode = _boundaryAs<String>(
      raw_marketCode,
      marketCodePointer,
      violations,
    );
    final Object? raw_appliedPromo = rawMap['appliedPromo'];
    String? _appliedPromo;
    if (raw_appliedPromo != null) {
      _appliedPromo = _boundaryAs<String>(
        raw_appliedPromo,
        appliedPromoPointer,
        violations,
      );
    }
    final Object? raw_locked = rawMap['locked'];
    final bool? _locked = _boundaryAs<bool>(
      raw_locked,
      lockedPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Cart>(targetType: 'Cart', violations: violations);
    }
    return BoundaryOk<Cart>(
      Cart.fromTrusted(
        cartId: _cartId!,
        tenantId: _tenantId!,
        marketCode: _marketCode!,
        appliedPromo: _appliedPromo,
        locked: _locked!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Cart',
      );
    }
    final map = <String, Object?>{};
    map['cartId'] = this.cartId;
    map['tenantId'] = this.tenantId;
    map['marketCode'] = this.marketCode;
    final _appliedPromo = this.appliedPromo;
    if (_appliedPromo != null) {
      map['appliedPromo'] = _appliedPromo;
    }
    map['locked'] = this.locked;
    return map;
  }

  static ZorphyBoundaryResult<Cart> fromJson(Map<String, dynamic> json) {
    return Cart.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Cart].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Cart, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cartIdPointer => ZorphyLens<Cart, Object?>(
        path: cartIdPointer,
        get: (root) => root.cartId,
        set: (root, value) => root.copyWith(cartId: value as String),
      ),
      tenantIdPointer => ZorphyLens<Cart, Object?>(
        path: tenantIdPointer,
        get: (root) => root.tenantId,
        set: (root, value) => root.copyWith(tenantId: value as String),
      ),
      marketCodePointer => ZorphyLens<Cart, Object?>(
        path: marketCodePointer,
        get: (root) => root.marketCode,
        set: (root, value) => root.copyWith(marketCode: value as String),
      ),
      appliedPromoPointer => ZorphyLens<Cart, Object?>(
        path: appliedPromoPointer,
        get: (root) => root.appliedPromo,
        set: (root, value) => root.copyWith(appliedPromo: value as String?),
      ),
      lockedPointer => ZorphyLens<Cart, Object?>(
        path: lockedPointer,
        get: (root) => root.locked,
        set: (root, value) => root.copyWith(locked: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class CartCopyWith {
  Cart call({
    String? cartId,
    String? tenantId,
    String? marketCode,
    Object? appliedPromo = _sentinel,
    bool? locked,
  });
}

final class _CartCopyWith implements CartCopyWith {
  const _CartCopyWith(this._value);

  final Cart _value;

  @override
  Cart call({
    Object? cartId,
    Object? tenantId,
    Object? marketCode,
    Object? appliedPromo = _sentinel,
    Object? locked,
  }) {
    _value;
    return Cart.fromTrusted(
      cartId: cartId == null ? _value.cartId : cartId as String,
      tenantId: tenantId == null ? _value.tenantId : tenantId as String,
      marketCode: marketCode == null ? _value.marketCode : marketCode as String,
      appliedPromo: _zorphyCopyWithIdentical(appliedPromo, _sentinel)
          ? _value.appliedPromo
          : appliedPromo as String?,
      locked: locked == null ? _value.locked : locked as bool,
    );
  }
}

final class CartPatch implements ZorphyPatch<Cart> {
  CartPatch({
    PatchValue<String> cartId = const PatchValue.unchanged(),
    PatchValue<String> tenantId = const PatchValue.unchanged(),
    PatchValue<String> marketCode = const PatchValue.unchanged(),
    PatchValue<String?> appliedPromo = const PatchValue.unchanged(),
    PatchValue<bool> locked = const PatchValue.unchanged(),
  }) : cartId = cartId,
       tenantId = tenantId,
       marketCode = marketCode,
       appliedPromo = appliedPromo,
       locked = locked;

  final PatchValue<String> cartId;

  final PatchValue<String> tenantId;

  final PatchValue<String> marketCode;

  final PatchValue<String?> appliedPromo;

  final PatchValue<bool> locked;

  CartPatch withCartId(String value) {
    return CartPatch(
      cartId: PatchValue.set(value),
      tenantId: this.tenantId,
      marketCode: this.marketCode,
      appliedPromo: this.appliedPromo,
      locked: this.locked,
    );
  }

  CartPatch withTenantId(String value) {
    return CartPatch(
      cartId: this.cartId,
      tenantId: PatchValue.set(value),
      marketCode: this.marketCode,
      appliedPromo: this.appliedPromo,
      locked: this.locked,
    );
  }

  CartPatch withMarketCode(String value) {
    return CartPatch(
      cartId: this.cartId,
      tenantId: this.tenantId,
      marketCode: PatchValue.set(value),
      appliedPromo: this.appliedPromo,
      locked: this.locked,
    );
  }

  CartPatch withAppliedPromo(String? value) {
    return CartPatch(
      cartId: this.cartId,
      tenantId: this.tenantId,
      marketCode: this.marketCode,
      appliedPromo: PatchValue.set(value),
      locked: this.locked,
    );
  }

  CartPatch withLocked(bool value) {
    return CartPatch(
      cartId: this.cartId,
      tenantId: this.tenantId,
      marketCode: this.marketCode,
      appliedPromo: this.appliedPromo,
      locked: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return cartId.isUnchanged &&
        tenantId.isUnchanged &&
        marketCode.isUnchanged &&
        appliedPromo.isUnchanged &&
        locked.isUnchanged;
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
        pointer.isEmpty ? Cart.cartIdPointer : '${Cart.cartIdPointer}$pointer',
      );
    }
    for (final pointer in this.tenantId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Cart.tenantIdPointer
            : '${Cart.tenantIdPointer}$pointer',
      );
    }
    for (final pointer in this.marketCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Cart.marketCodePointer
            : '${Cart.marketCodePointer}$pointer',
      );
    }
    for (final pointer in this.appliedPromo.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Cart.appliedPromoPointer
            : '${Cart.appliedPromoPointer}$pointer',
      );
    }
    for (final pointer in this.locked.changedPaths) {
      paths.add(
        pointer.isEmpty ? Cart.lockedPointer : '${Cart.lockedPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Cart apply(covariant Cart target) {
    if (isEmpty) return target;
    return target.copyWith(
      cartId: this.cartId.isUnchanged ? target.cartId : this.cartId.valueOrNull,
      tenantId: this.tenantId.isUnchanged
          ? target.tenantId
          : this.tenantId.valueOrNull,
      marketCode: this.marketCode.isUnchanged
          ? target.marketCode
          : this.marketCode.valueOrNull,
      appliedPromo: this.appliedPromo.isUnchanged
          ? target.appliedPromo
          : this.appliedPromo.valueOrNull,
      locked: this.locked.isUnchanged ? target.locked : this.locked.valueOrNull,
    );
  }

  @override
  CartPatch compose(ZorphyPatch<Cart> next) {
    if (next.isEmpty) return this;
    if (next is! CartPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CartPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CartPatch(
      cartId: next.cartId.isUnchanged ? this.cartId : next.cartId,
      tenantId: next.tenantId.isUnchanged ? this.tenantId : next.tenantId,
      marketCode: next.marketCode.isUnchanged
          ? this.marketCode
          : next.marketCode,
      appliedPromo: next.appliedPromo.isUnchanged
          ? this.appliedPromo
          : next.appliedPromo,
      locked: next.locked.isUnchanged ? this.locked : next.locked,
    );
  }

  @override
  CartPatch invert(Cart before) {
    return CartPatch(
      cartId: this.cartId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.cartId),
      tenantId: this.tenantId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.tenantId),
      marketCode: this.marketCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.marketCode),
      appliedPromo: this.appliedPromo.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.appliedPromo),
      locked: this.locked.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.locked),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.cartId.isSet) wire['cartId'] = this.cartId.valueOrNull;
    if (this.tenantId.isSet) wire['tenantId'] = this.tenantId.valueOrNull;
    if (this.marketCode.isSet) wire['marketCode'] = this.marketCode.valueOrNull;
    if (this.appliedPromo.isSet)
      wire['appliedPromo'] = this.appliedPromo.valueOrNull;
    if (this.locked.isSet) wire['locked'] = this.locked.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Cart',
      'patchKind': 'Cart',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CartPatch diff(Cart previous, Cart next) {
    if (identical(previous, next)) return CartPatch();
    final patch_cartId = previous.cartId != next.cartId
        ? PatchValue<String>.set(next.cartId)
        : const PatchValue<String>.unchanged();
    final patch_tenantId = previous.tenantId != next.tenantId
        ? PatchValue<String>.set(next.tenantId)
        : const PatchValue<String>.unchanged();
    final patch_marketCode = previous.marketCode != next.marketCode
        ? PatchValue<String>.set(next.marketCode)
        : const PatchValue<String>.unchanged();
    final patch_appliedPromo = previous.appliedPromo != next.appliedPromo
        ? PatchValue<String?>.set(next.appliedPromo)
        : const PatchValue<String?>.unchanged();
    final patch_locked = previous.locked != next.locked
        ? PatchValue<bool>.set(next.locked)
        : const PatchValue<bool>.unchanged();
    return CartPatch(
      cartId: patch_cartId,
      tenantId: patch_tenantId,
      marketCode: patch_marketCode,
      appliedPromo: patch_appliedPromo,
      locked: patch_locked,
    );
  }

  static ZorphyBoundaryResult<CartPatch> fromWire(Map<String, Object?> raw) {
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
    PatchValue<String>? tenantIdValue;
    if (ops != null && ops.containsKey('tenantId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['tenantId'],
        '$prefix/tenantId',
        violations,
      );
      tenantIdValue = (() {
        final tenantIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/tenantId',
          violations,
        );
        return tenantIdDecoded == null
            ? null
            : PatchValue<String>.set(tenantIdDecoded);
      })();
    }
    PatchValue<String>? marketCodeValue;
    if (ops != null && ops.containsKey('marketCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['marketCode'],
        '$prefix/marketCode',
        violations,
      );
      marketCodeValue = (() {
        final marketCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/marketCode',
          violations,
        );
        return marketCodeDecoded == null
            ? null
            : PatchValue<String>.set(marketCodeDecoded);
      })();
    }
    PatchValue<String?>? appliedPromoValue;
    if (ops != null && ops.containsKey('appliedPromo')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['appliedPromo'],
        '$prefix/appliedPromo',
        violations,
      );
      appliedPromoValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final appliedPromoDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/appliedPromo',
          violations,
        );
        return appliedPromoDecoded == null
            ? null
            : PatchValue<String?>.set(appliedPromoDecoded);
      })();
    }
    PatchValue<bool>? lockedValue;
    if (ops != null && ops.containsKey('locked')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['locked'],
        '$prefix/locked',
        violations,
      );
      lockedValue = (() {
        final lockedDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/locked',
          violations,
        );
        return lockedDecoded == null
            ? null
            : PatchValue<bool>.set(lockedDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CartPatch>(
        targetType: 'CartPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CartPatch>(
      CartPatch(
        cartId: cartIdValue ?? const PatchValue<String>.unchanged(),
        tenantId: tenantIdValue ?? const PatchValue<String>.unchanged(),
        marketCode: marketCodeValue ?? const PatchValue<String>.unchanged(),
        appliedPromo:
            appliedPromoValue ?? const PatchValue<String?>.unchanged(),
        locked: lockedValue ?? const PatchValue<bool>.unchanged(),
      ),
    );
  }
}

class CartMockData {
  CartMockData._();

  static Cart single({int seed = 0, int depth = 0}) {
    return Cart.fromTrusted(
      cartId: 'cartid-${seed}',
      tenantId: 'tenantid-${seed}',
      marketCode: 'marketcode-${seed}',
      appliedPromo: 'appliedpromo-${seed}',
      locked: seed.isEven,
    );
  }

  static Cart? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Cart> list({int count = 10}) {
    return List<Cart>.generate(count, (index) => single(seed: index));
  }

  static CartPatch samplePatch() {
    var patch = CartPatch();
    patch = patch.withCartId('cartid-${0}');
    patch = patch.withTenantId('tenantid-${0}');
    patch = patch.withMarketCode('marketcode-${0}');
    patch = patch.withAppliedPromo('appliedpromo-${0}');
    patch = patch.withLocked(0.isEven);
    return patch;
  }
}

class CartWireFixtures {
  CartWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CartMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('cartId'));
    maps.add(Map<String, Object?>.of(base)..['cartId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tenantId'));
    maps.add(Map<String, Object?>.of(base)..['tenantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('marketCode'));
    maps.add(Map<String, Object?>.of(base)..['marketCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['appliedPromo'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('locked'));
    maps.add(Map<String, Object?>.of(base)..['locked'] = 'not-a-bool');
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

/// Typed lenses over [Cart] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Cart.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CartLenses {
  const CartLenses();

  ZorphyLens<Cart, String> get cartId => const ZorphyLens<Cart, String>(
    path: Cart.cartIdPointer,
    get: _getCartId,
    set: _setCartId,
  );

  static String _getCartId(Cart root) => root.cartId;

  static Cart _setCartId(Cart root, String value) =>
      root.copyWith(cartId: value);

  ZorphyLens<Cart, String> get tenantId => const ZorphyLens<Cart, String>(
    path: Cart.tenantIdPointer,
    get: _getTenantId,
    set: _setTenantId,
  );

  static String _getTenantId(Cart root) => root.tenantId;

  static Cart _setTenantId(Cart root, String value) =>
      root.copyWith(tenantId: value);

  ZorphyLens<Cart, String> get marketCode => const ZorphyLens<Cart, String>(
    path: Cart.marketCodePointer,
    get: _getMarketCode,
    set: _setMarketCode,
  );

  static String _getMarketCode(Cart root) => root.marketCode;

  static Cart _setMarketCode(Cart root, String value) =>
      root.copyWith(marketCode: value);

  ZorphyLens<Cart, String?> get appliedPromo => const ZorphyLens<Cart, String?>(
    path: Cart.appliedPromoPointer,
    get: _getAppliedPromo,
    set: _setAppliedPromo,
  );

  static String? _getAppliedPromo(Cart root) => root.appliedPromo;

  static Cart _setAppliedPromo(Cart root, String? value) =>
      root.copyWith(appliedPromo: value);

  ZorphyLens<Cart, bool> get locked => const ZorphyLens<Cart, bool>(
    path: Cart.lockedPointer,
    get: _getLocked,
    set: _setLocked,
  );

  static bool _getLocked(Cart root) => root.locked;

  static Cart _setLocked(Cart root, bool value) => root.copyWith(locked: value);
}

/// Typed field descriptors over [Cart] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CartFields.all`.
abstract final class CartFields {
  static const ZorphyField<Cart, String> cartId = ZorphyField<Cart, String>(
    name: 'cartId',
    jsonKey: 'cartId',
    pointer: Cart.cartIdPointer,
    get: _getCartId,
    set: _setCartId,
  );

  static const ZorphyField<Cart, String> tenantId = ZorphyField<Cart, String>(
    name: 'tenantId',
    jsonKey: 'tenantId',
    pointer: Cart.tenantIdPointer,
    get: _getTenantId,
    set: _setTenantId,
  );

  static const ZorphyField<Cart, String> marketCode = ZorphyField<Cart, String>(
    name: 'marketCode',
    jsonKey: 'marketCode',
    pointer: Cart.marketCodePointer,
    get: _getMarketCode,
    set: _setMarketCode,
  );

  static const ZorphyField<Cart, String?> appliedPromo =
      ZorphyField<Cart, String?>(
        name: 'appliedPromo',
        jsonKey: 'appliedPromo',
        pointer: Cart.appliedPromoPointer,
        get: _getAppliedPromo,
        set: _setAppliedPromo,
      );

  static const ZorphyField<Cart, bool> locked = ZorphyField<Cart, bool>(
    name: 'locked',
    jsonKey: 'locked',
    pointer: Cart.lockedPointer,
    get: _getLocked,
    set: _setLocked,
  );

  static final List<ZorphyField<Cart, Object?>> all = List.unmodifiable([
    cartId.asObject,
    tenantId.asObject,
    marketCode.asObject,
    appliedPromo.asObject,
    locked.asObject,
  ]);

  static String _getCartId(Cart root) => root.cartId;

  static Cart _setCartId(Cart root, String value) =>
      root.copyWith(cartId: value);

  static String _getTenantId(Cart root) => root.tenantId;

  static Cart _setTenantId(Cart root, String value) =>
      root.copyWith(tenantId: value);

  static String _getMarketCode(Cart root) => root.marketCode;

  static Cart _setMarketCode(Cart root, String value) =>
      root.copyWith(marketCode: value);

  static String? _getAppliedPromo(Cart root) => root.appliedPromo;

  static Cart _setAppliedPromo(Cart root, String? value) =>
      root.copyWith(appliedPromo: value);

  static bool _getLocked(Cart root) => root.locked;

  static Cart _setLocked(Cart root, bool value) => root.copyWith(locked: value);
}

/// The reflection-free descriptor for [Cart] (issue #251).
final class _CartDescriptor
    implements
        ZorphySingleKeyDescriptor<Cart>,
        ZorphyPatchWireDecodable<Cart>,
        ZorphyKeyMapDigestible<Cart>,
        ZorphySingleKeyDigestible<Cart> {
  const _CartDescriptor._();

  String get typeName {
    return 'Cart';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<Cart, Object?>> get principalKeyFields {
    return [
      Field<Cart, Object?>(
        'cartId',
        (entity) => entity.cartId,
        (entity, value) => entity.copyWith(cartId: value as String),
      ),
    ];
  }

  Field<Cart, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Cart entity) {
    return <String, Object?>{'cartId': entity.cartId};
  }

  ZorphyBoundaryResult<void> validateKey(Cart entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Cart',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Cart entity) {
    return _keySegment('cartId', entity.cartId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'cartId', 'expected String');
    }
    return _keySegment('cartId', key);
  }

  Object? keyComponent(Cart entity, String field) {
    switch (field) {
      case 'cartId':
        return entity.cartId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['cartId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Cart.cartIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Cart',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<Cart, Object?>> get fields {
    return [
      Field<Cart, Object?>(
        'cartId',
        (entity) => entity.cartId,
        (entity, value) => entity.copyWith(cartId: value as String),
      ),
      Field<Cart, Object?>(
        'tenantId',
        (entity) => entity.tenantId,
        (entity, value) => entity.copyWith(tenantId: value as String),
      ),
      Field<Cart, Object?>(
        'marketCode',
        (entity) => entity.marketCode,
        (entity, value) => entity.copyWith(marketCode: value as String),
      ),
      Field<Cart, Object?>(
        'appliedPromo',
        (entity) => entity.appliedPromo,
        (entity, value) => entity.copyWith(appliedPromo: value as String?),
      ),
      Field<Cart, Object?>(
        'locked',
        (entity) => entity.locked,
        (entity, value) => entity.copyWith(locked: value as bool),
      ),
    ];
  }

  List<ZorphyIndex<Cart>> get indexes {
    return const <ZorphyIndex<Cart>>[];
  }

  ZorphyPatch<Cart> diff(Cart previous, Cart next) {
    return CartPatch.diff(previous, next);
  }

  Cart applyPatch(Cart entity, ZorphyPatch<Cart> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Cart entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Cart> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Cart.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Cart>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CartPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Cart>>>(
          (value) => BoundaryOk<ZorphyPatch<Cart>>(value),
          (error) => BoundaryErr<ZorphyPatch<Cart>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('cartId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Cart entity) {
    return entity.cartId;
  }

  Field<Cart, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(ZorphyPatch<Cart> a, ZorphyPatch<Cart> b) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<Cart> composePatches(
    ZorphyPatch<Cart> base,
    ZorphyPatch<Cart> next,
  ) {
    return base.compose(next);
  }
}
