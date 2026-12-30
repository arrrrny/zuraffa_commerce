// dart format width=80
part of 'apply_promo_intent.dart';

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

/// Typed lenses over [ApplyPromoIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ApplyPromoIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ApplyPromoIntentLenses {
  const ApplyPromoIntentLenses();

  ZorphyLens<ApplyPromoIntent, String> get cartId =>
      const ZorphyLens<ApplyPromoIntent, String>(
        path: ApplyPromoIntent.cartIdPointer,
        get: _getCartId,
        set: _setCartId,
      );

  static String _getCartId(ApplyPromoIntent root) => root.cartId;

  static ApplyPromoIntent _setCartId(ApplyPromoIntent root, String value) =>
      root.copyWith(cartId: value);

  ZorphyLens<ApplyPromoIntent, String> get promoCode =>
      const ZorphyLens<ApplyPromoIntent, String>(
        path: ApplyPromoIntent.promoCodePointer,
        get: _getPromoCode,
        set: _setPromoCode,
      );

  static String _getPromoCode(ApplyPromoIntent root) => root.promoCode;

  static ApplyPromoIntent _setPromoCode(ApplyPromoIntent root, String value) =>
      root.copyWith(promoCode: value);
}

final class ApplyPromoIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  ApplyPromoIntent({required this.cartId, required this.promoCode});

  final String cartId;

  final String promoCode;

  static const ZorphyIntentDescriptor<ApplyPromoIntent> descriptor =
      _ApplyPromoIntentDescriptor._();

  static const ApplyPromoIntentLenses lenses = ApplyPromoIntentLenses();

  static const String cartIdPointer = '/cartId';

  static const String promoCodePointer = '/promoCode';

  static ZorphyBoundaryResult<ApplyPromoIntent> fromWire(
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
      return BoundaryErr<ApplyPromoIntent>(
        targetType: 'ApplyPromoIntent',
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
    if (tag != 'apply_promo_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'apply_promo_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'cartId', 'promoCode', 'kind'}.contains(key)) {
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
    final Object? raw_promoCode = rawMap['promoCode'];
    final String? _promoCode = _boundaryAs<String>(
      raw_promoCode,
      '/promoCode',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ApplyPromoIntent>(
        targetType: 'ApplyPromoIntent',
        violations: violations,
      );
    }
    return BoundaryOk<ApplyPromoIntent>(
      ApplyPromoIntent(cartId: _cartId!, promoCode: _promoCode!),
    );
  }

  String get intentName => r'ApplyPromoIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'apply_promo_intent',
      'cartId': this.cartId,
      'promoCode': this.promoCode,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'cartId': this.cartId,
    'promoCode': this.promoCode,
  });

  ApplyPromoIntentCopyWith get copyWith => _ApplyPromoIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is ApplyPromoIntent &&
        this.cartId == other.cartId &&
        this.promoCode == other.promoCode;
  }

  @override
  int get hashCode => Object.hashAll([cartId, promoCode]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyPromoIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyPromoIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cartIdPointer => ZorphyLens<ApplyPromoIntent, Object?>(
        path: cartIdPointer,
        get: (root) => root.cartId,
        set: (root, value) => root.copyWith(cartId: value as String),
      ),
      promoCodePointer => ZorphyLens<ApplyPromoIntent, Object?>(
        path: promoCodePointer,
        get: (root) => root.promoCode,
        set: (root, value) => root.copyWith(promoCode: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ApplyPromoIntentCopyWith {
  ApplyPromoIntent call({String? cartId, String? promoCode});
}

final class _ApplyPromoIntentCopyWith implements ApplyPromoIntentCopyWith {
  const _ApplyPromoIntentCopyWith(this._value);

  final ApplyPromoIntent _value;

  @override
  ApplyPromoIntent call({Object? cartId, Object? promoCode}) {
    _value;
    return ApplyPromoIntent(
      cartId: cartId == null ? _value.cartId : cartId as String,
      promoCode: promoCode == null ? _value.promoCode : promoCode as String,
    );
  }
}

class _ApplyPromoIntentDescriptor
    implements ZorphyIntentDescriptor<ApplyPromoIntent> {
  const _ApplyPromoIntentDescriptor._();

  String get intentName => r'ApplyPromoIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<ApplyPromoIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<ApplyPromoIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return ApplyPromoIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class ApplyPromoIntentMockData {
  ApplyPromoIntentMockData._();

  static ApplyPromoIntent single({int seed = 0, int depth = 0}) {
    return ApplyPromoIntent(
      cartId: 'cartid-${seed}',
      promoCode: 'promocode-${seed}',
    );
  }

  static ApplyPromoIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyPromoIntent> list({int count = 10}) {
    return List<ApplyPromoIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ApplyPromoIntentWireFixtures {
  ApplyPromoIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ApplyPromoIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('cartId'));
    maps.add(Map<String, Object?>.of(base)..['cartId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('promoCode'));
    maps.add(Map<String, Object?>.of(base)..['promoCode'] = 12345);
    return maps;
  }
}

final class ApplyPromoIntentWireCodecs {
  ApplyPromoIntentWireCodecs._();

  static final ZorphyWireCodecTable<ApplyPromoIntent> table =
      ZorphyWireCodecTable<ApplyPromoIntent>(
        <ZorphyWireCodecEntry<ApplyPromoIntent>>[
          ZorphyWireCodecEntry<ApplyPromoIntent>(
            typeName: 'apply_promo_intent',
            matches: (Object? value) => value is ApplyPromoIntent,
            encode: (ApplyPromoIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ApplyPromoIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
