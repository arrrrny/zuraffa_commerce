// dart format width=80
part of 'switch_market_intent.dart';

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

/// Typed lenses over [SwitchMarketIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SwitchMarketIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SwitchMarketIntentLenses {
  const SwitchMarketIntentLenses();

  ZorphyLens<SwitchMarketIntent, String> get marketCode =>
      const ZorphyLens<SwitchMarketIntent, String>(
        path: SwitchMarketIntent.marketCodePointer,
        get: _getMarketCode,
        set: _setMarketCode,
      );

  static String _getMarketCode(SwitchMarketIntent root) => root.marketCode;

  static SwitchMarketIntent _setMarketCode(
    SwitchMarketIntent root,
    String value,
  ) => root.copyWith(marketCode: value);
}

final class SwitchMarketIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  SwitchMarketIntent({required this.marketCode});

  final String marketCode;

  static const ZorphyIntentDescriptor<SwitchMarketIntent> descriptor =
      _SwitchMarketIntentDescriptor._();

  static const SwitchMarketIntentLenses lenses = SwitchMarketIntentLenses();

  static const String marketCodePointer = '/marketCode';

  static ZorphyBoundaryResult<SwitchMarketIntent> fromWire(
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
      return BoundaryErr<SwitchMarketIntent>(
        targetType: 'SwitchMarketIntent',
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
    if (tag != 'switch_market_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'switch_market_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'marketCode', 'kind'}.contains(key)) {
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
    final Object? raw_marketCode = rawMap['marketCode'];
    final String? _marketCode = _boundaryAs<String>(
      raw_marketCode,
      '/marketCode',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SwitchMarketIntent>(
        targetType: 'SwitchMarketIntent',
        violations: violations,
      );
    }
    return BoundaryOk<SwitchMarketIntent>(
      SwitchMarketIntent(marketCode: _marketCode!),
    );
  }

  String get intentName => r'SwitchMarketIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'switch_market_intent',
      'marketCode': this.marketCode,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'marketCode': this.marketCode});

  SwitchMarketIntentCopyWith get copyWith => _SwitchMarketIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is SwitchMarketIntent && this.marketCode == other.marketCode;
  }

  @override
  int get hashCode => Object.hashAll([marketCode]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SwitchMarketIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SwitchMarketIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      marketCodePointer => ZorphyLens<SwitchMarketIntent, Object?>(
        path: marketCodePointer,
        get: (root) => root.marketCode,
        set: (root, value) => root.copyWith(marketCode: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SwitchMarketIntentCopyWith {
  SwitchMarketIntent call({String? marketCode});
}

final class _SwitchMarketIntentCopyWith implements SwitchMarketIntentCopyWith {
  const _SwitchMarketIntentCopyWith(this._value);

  final SwitchMarketIntent _value;

  @override
  SwitchMarketIntent call({Object? marketCode}) {
    _value;
    return SwitchMarketIntent(
      marketCode: marketCode == null ? _value.marketCode : marketCode as String,
    );
  }
}

class _SwitchMarketIntentDescriptor
    implements ZorphyIntentDescriptor<SwitchMarketIntent> {
  const _SwitchMarketIntentDescriptor._();

  String get intentName => r'SwitchMarketIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<SwitchMarketIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<SwitchMarketIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return SwitchMarketIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class SwitchMarketIntentMockData {
  SwitchMarketIntentMockData._();

  static SwitchMarketIntent single({int seed = 0, int depth = 0}) {
    return SwitchMarketIntent(marketCode: 'marketcode-${seed}');
  }

  static SwitchMarketIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SwitchMarketIntent> list({int count = 10}) {
    return List<SwitchMarketIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SwitchMarketIntentWireFixtures {
  SwitchMarketIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SwitchMarketIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('marketCode'));
    maps.add(Map<String, Object?>.of(base)..['marketCode'] = 12345);
    return maps;
  }
}

final class SwitchMarketIntentWireCodecs {
  SwitchMarketIntentWireCodecs._();

  static final ZorphyWireCodecTable<SwitchMarketIntent> table =
      ZorphyWireCodecTable<SwitchMarketIntent>(
        <ZorphyWireCodecEntry<SwitchMarketIntent>>[
          ZorphyWireCodecEntry<SwitchMarketIntent>(
            typeName: 'switch_market_intent',
            matches: (Object? value) => value is SwitchMarketIntent,
            encode: (SwitchMarketIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                SwitchMarketIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
