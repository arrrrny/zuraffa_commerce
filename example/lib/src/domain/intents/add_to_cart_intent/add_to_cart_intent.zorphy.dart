// dart format width=80
part of 'add_to_cart_intent.dart';

// ignore_for_file: type=lint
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

/// Typed lenses over [AddToCartIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddToCartIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddToCartIntentLenses {
  const AddToCartIntentLenses();

  ZorphyLens<AddToCartIntent, String> get cartId =>
      const ZorphyLens<AddToCartIntent, String>(
        path: AddToCartIntent.cartIdPointer,
        get: _getCartId,
        set: _setCartId,
      );

  static String _getCartId(AddToCartIntent root) => root.cartId;

  static AddToCartIntent _setCartId(AddToCartIntent root, String value) =>
      root.copyWith(cartId: value);

  ZorphyLens<AddToCartIntent, String> get variantKey =>
      const ZorphyLens<AddToCartIntent, String>(
        path: AddToCartIntent.variantKeyPointer,
        get: _getVariantKey,
        set: _setVariantKey,
      );

  static String _getVariantKey(AddToCartIntent root) => root.variantKey;

  static AddToCartIntent _setVariantKey(AddToCartIntent root, String value) =>
      root.copyWith(variantKey: value);

  ZorphyLens<AddToCartIntent, int> get quantity =>
      const ZorphyLens<AddToCartIntent, int>(
        path: AddToCartIntent.quantityPointer,
        get: _getQuantity,
        set: _setQuantity,
      );

  static int _getQuantity(AddToCartIntent root) => root.quantity;

  static AddToCartIntent _setQuantity(AddToCartIntent root, int value) =>
      root.copyWith(quantity: value);
}

final class AddToCartIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  AddToCartIntent({
    required this.cartId,
    required this.variantKey,
    required this.quantity,
  });

  final String cartId;

  final String variantKey;

  final int quantity;

  static const ZorphyIntentDescriptor<AddToCartIntent> descriptor =
      _AddToCartIntentDescriptor._();

  static const AddToCartIntentLenses lenses = AddToCartIntentLenses();

  static const String cartIdPointer = '/cartId';

  static const String variantKeyPointer = '/variantKey';

  static const String quantityPointer = '/quantity';

  static ZorphyBoundaryResult<AddToCartIntent> fromWire(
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
      return BoundaryErr<AddToCartIntent>(
        targetType: 'AddToCartIntent',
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
    final Object? tag = rawMap['kind'];
    if (tag != 'add_to_cart_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'add_to_cart_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'cartId',
          'variantKey',
          'quantity',
          'kind',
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
      '/cartId',
      violations,
    );
    final Object? raw_variantKey = rawMap['variantKey'];
    final String? _variantKey = _boundaryAs<String>(
      raw_variantKey,
      '/variantKey',
      violations,
    );
    final Object? raw_quantity = rawMap['quantity'];
    final int? _quantity = _boundaryAs<int>(
      raw_quantity,
      '/quantity',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<AddToCartIntent>(
        targetType: 'AddToCartIntent',
        violations: violations,
      );
    }
    return BoundaryOk<AddToCartIntent>(
      AddToCartIntent(
        cartId: _cartId!,
        variantKey: _variantKey!,
        quantity: _quantity!,
      ),
    );
  }

  String get intentName => r'AddToCartIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'add_to_cart_intent',
      'cartId': this.cartId,
      'variantKey': this.variantKey,
      'quantity': this.quantity,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'cartId': this.cartId,
    'variantKey': this.variantKey,
    'quantity': this.quantity,
  });

  AddToCartIntentCopyWith get copyWith => _AddToCartIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is AddToCartIntent &&
        this.cartId == other.cartId &&
        this.variantKey == other.variantKey &&
        this.quantity == other.quantity;
  }

  @override
  int get hashCode => Object.hashAll([cartId, variantKey, quantity]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddToCartIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddToCartIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cartIdPointer => ZorphyLens<AddToCartIntent, Object?>(
        path: cartIdPointer,
        get: (root) => root.cartId,
        set: (root, value) => root.copyWith(cartId: value as String),
      ),
      variantKeyPointer => ZorphyLens<AddToCartIntent, Object?>(
        path: variantKeyPointer,
        get: (root) => root.variantKey,
        set: (root, value) => root.copyWith(variantKey: value as String),
      ),
      quantityPointer => ZorphyLens<AddToCartIntent, Object?>(
        path: quantityPointer,
        get: (root) => root.quantity,
        set: (root, value) => root.copyWith(quantity: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class AddToCartIntentCopyWith {
  AddToCartIntent call({String? cartId, String? variantKey, int? quantity});
}

final class _AddToCartIntentCopyWith implements AddToCartIntentCopyWith {
  const _AddToCartIntentCopyWith(this._value);

  final AddToCartIntent _value;

  @override
  AddToCartIntent call({Object? cartId, Object? variantKey, Object? quantity}) {
    _value;
    return AddToCartIntent(
      cartId: cartId == null ? _value.cartId : cartId as String,
      variantKey: variantKey == null ? _value.variantKey : variantKey as String,
      quantity: quantity == null ? _value.quantity : quantity as int,
    );
  }
}

class _AddToCartIntentDescriptor
    implements ZorphyIntentDescriptor<AddToCartIntent> {
  const _AddToCartIntentDescriptor._();

  String get intentName => r'AddToCartIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<AddToCartIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<AddToCartIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return AddToCartIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class AddToCartIntentMockData {
  AddToCartIntentMockData._();

  static AddToCartIntent single({int seed = 0, int depth = 0}) {
    return AddToCartIntent(
      cartId: 'cartid-${seed}',
      variantKey: 'variantkey-${seed}',
      quantity: seed % 97 + 555,
    );
  }

  static AddToCartIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddToCartIntent> list({int count = 10}) {
    return List<AddToCartIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddToCartIntentWireFixtures {
  AddToCartIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddToCartIntentMockData.single(seed: seed).toWire();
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
    return maps;
  }
}

final class AddToCartIntentWireCodecs {
  AddToCartIntentWireCodecs._();

  static final ZorphyWireCodecTable<AddToCartIntent> table =
      ZorphyWireCodecTable<AddToCartIntent>(
        <ZorphyWireCodecEntry<AddToCartIntent>>[
          ZorphyWireCodecEntry<AddToCartIntent>(
            typeName: 'add_to_cart_intent',
            matches: (Object? value) => value is AddToCartIntent,
            encode: (AddToCartIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                AddToCartIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
