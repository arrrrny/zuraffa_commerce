// dart format width=80
part of 'toggle_wishlist_intent.dart';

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

/// Typed lenses over [ToggleWishlistIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ToggleWishlistIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ToggleWishlistIntentLenses {
  const ToggleWishlistIntentLenses();

  ZorphyLens<ToggleWishlistIntent, String> get productKey =>
      const ZorphyLens<ToggleWishlistIntent, String>(
        path: ToggleWishlistIntent.productKeyPointer,
        get: _getProductKey,
        set: _setProductKey,
      );

  static String _getProductKey(ToggleWishlistIntent root) => root.productKey;

  static ToggleWishlistIntent _setProductKey(
    ToggleWishlistIntent root,
    String value,
  ) => root.copyWith(productKey: value);
}

final class ToggleWishlistIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  ToggleWishlistIntent({required this.productKey});

  final String productKey;

  static const ZorphyIntentDescriptor<ToggleWishlistIntent> descriptor =
      _ToggleWishlistIntentDescriptor._();

  static const ToggleWishlistIntentLenses lenses = ToggleWishlistIntentLenses();

  static const String productKeyPointer = '/productKey';

  static ZorphyBoundaryResult<ToggleWishlistIntent> fromWire(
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
      return BoundaryErr<ToggleWishlistIntent>(
        targetType: 'ToggleWishlistIntent',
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
    if (tag != 'toggle_wishlist_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'toggle_wishlist_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'productKey', 'kind'}.contains(key)) {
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
    final Object? raw_productKey = rawMap['productKey'];
    final String? _productKey = _boundaryAs<String>(
      raw_productKey,
      '/productKey',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ToggleWishlistIntent>(
        targetType: 'ToggleWishlistIntent',
        violations: violations,
      );
    }
    return BoundaryOk<ToggleWishlistIntent>(
      ToggleWishlistIntent(productKey: _productKey!),
    );
  }

  String get intentName => r'ToggleWishlistIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'toggle_wishlist_intent',
      'productKey': this.productKey,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'productKey': this.productKey});

  ToggleWishlistIntentCopyWith get copyWith =>
      _ToggleWishlistIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is ToggleWishlistIntent && this.productKey == other.productKey;
  }

  @override
  int get hashCode => Object.hashAll([productKey]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ToggleWishlistIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ToggleWishlistIntent, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      productKeyPointer => ZorphyLens<ToggleWishlistIntent, Object?>(
        path: productKeyPointer,
        get: (root) => root.productKey,
        set: (root, value) => root.copyWith(productKey: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ToggleWishlistIntentCopyWith {
  ToggleWishlistIntent call({String? productKey});
}

final class _ToggleWishlistIntentCopyWith
    implements ToggleWishlistIntentCopyWith {
  const _ToggleWishlistIntentCopyWith(this._value);

  final ToggleWishlistIntent _value;

  @override
  ToggleWishlistIntent call({Object? productKey}) {
    _value;
    return ToggleWishlistIntent(
      productKey: productKey == null ? _value.productKey : productKey as String,
    );
  }
}

class _ToggleWishlistIntentDescriptor
    implements ZorphyIntentDescriptor<ToggleWishlistIntent> {
  const _ToggleWishlistIntentDescriptor._();

  String get intentName => r'ToggleWishlistIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<ToggleWishlistIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<ToggleWishlistIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return ToggleWishlistIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class ToggleWishlistIntentMockData {
  ToggleWishlistIntentMockData._();

  static ToggleWishlistIntent single({int seed = 0, int depth = 0}) {
    return ToggleWishlistIntent(productKey: 'productkey-${seed}');
  }

  static ToggleWishlistIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ToggleWishlistIntent> list({int count = 10}) {
    return List<ToggleWishlistIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ToggleWishlistIntentWireFixtures {
  ToggleWishlistIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ToggleWishlistIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('productKey'));
    maps.add(Map<String, Object?>.of(base)..['productKey'] = 12345);
    return maps;
  }
}

final class ToggleWishlistIntentWireCodecs {
  ToggleWishlistIntentWireCodecs._();

  static final ZorphyWireCodecTable<ToggleWishlistIntent> table =
      ZorphyWireCodecTable<ToggleWishlistIntent>(
        <ZorphyWireCodecEntry<ToggleWishlistIntent>>[
          ZorphyWireCodecEntry<ToggleWishlistIntent>(
            typeName: 'toggle_wishlist_intent',
            matches: (Object? value) => value is ToggleWishlistIntent,
            encode: (ToggleWishlistIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ToggleWishlistIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
