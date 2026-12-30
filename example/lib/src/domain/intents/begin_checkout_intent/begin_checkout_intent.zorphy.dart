// dart format width=80
part of 'begin_checkout_intent.dart';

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

/// Typed lenses over [BeginCheckoutIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `BeginCheckoutIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class BeginCheckoutIntentLenses {
  const BeginCheckoutIntentLenses();

  ZorphyLens<BeginCheckoutIntent, String> get cartId =>
      const ZorphyLens<BeginCheckoutIntent, String>(
        path: BeginCheckoutIntent.cartIdPointer,
        get: _getCartId,
        set: _setCartId,
      );

  static String _getCartId(BeginCheckoutIntent root) => root.cartId;

  static BeginCheckoutIntent _setCartId(
    BeginCheckoutIntent root,
    String value,
  ) => root.copyWith(cartId: value);
}

final class BeginCheckoutIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  BeginCheckoutIntent({required this.cartId});

  final String cartId;

  static const ZorphyIntentDescriptor<BeginCheckoutIntent> descriptor =
      _BeginCheckoutIntentDescriptor._();

  static const BeginCheckoutIntentLenses lenses = BeginCheckoutIntentLenses();

  static const String cartIdPointer = '/cartId';

  static ZorphyBoundaryResult<BeginCheckoutIntent> fromWire(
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
      return BoundaryErr<BeginCheckoutIntent>(
        targetType: 'BeginCheckoutIntent',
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
    if (tag != 'begin_checkout_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'begin_checkout_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'cartId', 'kind'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<BeginCheckoutIntent>(
        targetType: 'BeginCheckoutIntent',
        violations: violations,
      );
    }
    return BoundaryOk<BeginCheckoutIntent>(
      BeginCheckoutIntent(cartId: _cartId!),
    );
  }

  String get intentName => r'BeginCheckoutIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'begin_checkout_intent',
      'cartId': this.cartId,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'cartId': this.cartId});

  BeginCheckoutIntentCopyWith get copyWith =>
      _BeginCheckoutIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is BeginCheckoutIntent && this.cartId == other.cartId;
  }

  @override
  int get hashCode => Object.hashAll([cartId]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [BeginCheckoutIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<BeginCheckoutIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cartIdPointer => ZorphyLens<BeginCheckoutIntent, Object?>(
        path: cartIdPointer,
        get: (root) => root.cartId,
        set: (root, value) => root.copyWith(cartId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class BeginCheckoutIntentCopyWith {
  BeginCheckoutIntent call({String? cartId});
}

final class _BeginCheckoutIntentCopyWith
    implements BeginCheckoutIntentCopyWith {
  const _BeginCheckoutIntentCopyWith(this._value);

  final BeginCheckoutIntent _value;

  @override
  BeginCheckoutIntent call({Object? cartId}) {
    _value;
    return BeginCheckoutIntent(
      cartId: cartId == null ? _value.cartId : cartId as String,
    );
  }
}

class _BeginCheckoutIntentDescriptor
    implements ZorphyIntentDescriptor<BeginCheckoutIntent> {
  const _BeginCheckoutIntentDescriptor._();

  String get intentName => r'BeginCheckoutIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<BeginCheckoutIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<BeginCheckoutIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return BeginCheckoutIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class BeginCheckoutIntentMockData {
  BeginCheckoutIntentMockData._();

  static BeginCheckoutIntent single({int seed = 0, int depth = 0}) {
    return BeginCheckoutIntent(cartId: 'cartid-${seed}');
  }

  static BeginCheckoutIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<BeginCheckoutIntent> list({int count = 10}) {
    return List<BeginCheckoutIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class BeginCheckoutIntentWireFixtures {
  BeginCheckoutIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return BeginCheckoutIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('cartId'));
    maps.add(Map<String, Object?>.of(base)..['cartId'] = 12345);
    return maps;
  }
}

final class BeginCheckoutIntentWireCodecs {
  BeginCheckoutIntentWireCodecs._();

  static final ZorphyWireCodecTable<BeginCheckoutIntent> table =
      ZorphyWireCodecTable<BeginCheckoutIntent>(
        <ZorphyWireCodecEntry<BeginCheckoutIntent>>[
          ZorphyWireCodecEntry<BeginCheckoutIntent>(
            typeName: 'begin_checkout_intent',
            matches: (Object? value) => value is BeginCheckoutIntent,
            encode: (BeginCheckoutIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                BeginCheckoutIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
