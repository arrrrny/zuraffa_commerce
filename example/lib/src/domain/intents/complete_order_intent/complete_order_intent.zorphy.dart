// dart format width=80
part of 'complete_order_intent.dart';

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

/// Typed lenses over [CompleteOrderIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CompleteOrderIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CompleteOrderIntentLenses {
  const CompleteOrderIntentLenses();

  ZorphyLens<CompleteOrderIntent, String> get checkoutId =>
      const ZorphyLens<CompleteOrderIntent, String>(
        path: CompleteOrderIntent.checkoutIdPointer,
        get: _getCheckoutId,
        set: _setCheckoutId,
      );

  static String _getCheckoutId(CompleteOrderIntent root) => root.checkoutId;

  static CompleteOrderIntent _setCheckoutId(
    CompleteOrderIntent root,
    String value,
  ) => root.copyWith(checkoutId: value);

  ZorphyLens<CompleteOrderIntent, String> get idempotencyKey =>
      const ZorphyLens<CompleteOrderIntent, String>(
        path: CompleteOrderIntent.idempotencyKeyPointer,
        get: _getIdempotencyKey,
        set: _setIdempotencyKey,
      );

  static String _getIdempotencyKey(CompleteOrderIntent root) =>
      root.idempotencyKey;

  static CompleteOrderIntent _setIdempotencyKey(
    CompleteOrderIntent root,
    String value,
  ) => root.copyWith(idempotencyKey: value);
}

final class CompleteOrderIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  CompleteOrderIntent({required this.checkoutId, required this.idempotencyKey});

  final String checkoutId;

  final String idempotencyKey;

  static const ZorphyIntentDescriptor<CompleteOrderIntent> descriptor =
      _CompleteOrderIntentDescriptor._();

  static const CompleteOrderIntentLenses lenses = CompleteOrderIntentLenses();

  static const String checkoutIdPointer = '/checkoutId';

  static const String idempotencyKeyPointer = '/idempotencyKey';

  static ZorphyBoundaryResult<CompleteOrderIntent> fromWire(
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
      return BoundaryErr<CompleteOrderIntent>(
        targetType: 'CompleteOrderIntent',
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
    if (tag != 'complete_order_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'complete_order_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'checkoutId', 'idempotencyKey', 'kind'}.contains(key)) {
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
    final Object? raw_checkoutId = rawMap['checkoutId'];
    final String? _checkoutId = _boundaryAs<String>(
      raw_checkoutId,
      '/checkoutId',
      violations,
    );
    final Object? raw_idempotencyKey = rawMap['idempotencyKey'];
    final String? _idempotencyKey = _boundaryAs<String>(
      raw_idempotencyKey,
      '/idempotencyKey',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CompleteOrderIntent>(
        targetType: 'CompleteOrderIntent',
        violations: violations,
      );
    }
    return BoundaryOk<CompleteOrderIntent>(
      CompleteOrderIntent(
        checkoutId: _checkoutId!,
        idempotencyKey: _idempotencyKey!,
      ),
    );
  }

  String get intentName => r'CompleteOrderIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'complete_order_intent',
      'checkoutId': this.checkoutId,
      'idempotencyKey': this.idempotencyKey,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'checkoutId': this.checkoutId,
    'idempotencyKey': this.idempotencyKey,
  });

  CompleteOrderIntentCopyWith get copyWith =>
      _CompleteOrderIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is CompleteOrderIntent &&
        this.checkoutId == other.checkoutId &&
        this.idempotencyKey == other.idempotencyKey;
  }

  @override
  int get hashCode => Object.hashAll([checkoutId, idempotencyKey]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CompleteOrderIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CompleteOrderIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      checkoutIdPointer => ZorphyLens<CompleteOrderIntent, Object?>(
        path: checkoutIdPointer,
        get: (root) => root.checkoutId,
        set: (root, value) => root.copyWith(checkoutId: value as String),
      ),
      idempotencyKeyPointer => ZorphyLens<CompleteOrderIntent, Object?>(
        path: idempotencyKeyPointer,
        get: (root) => root.idempotencyKey,
        set: (root, value) => root.copyWith(idempotencyKey: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CompleteOrderIntentCopyWith {
  CompleteOrderIntent call({String? checkoutId, String? idempotencyKey});
}

final class _CompleteOrderIntentCopyWith
    implements CompleteOrderIntentCopyWith {
  const _CompleteOrderIntentCopyWith(this._value);

  final CompleteOrderIntent _value;

  @override
  CompleteOrderIntent call({Object? checkoutId, Object? idempotencyKey}) {
    _value;
    return CompleteOrderIntent(
      checkoutId: checkoutId == null ? _value.checkoutId : checkoutId as String,
      idempotencyKey: idempotencyKey == null
          ? _value.idempotencyKey
          : idempotencyKey as String,
    );
  }
}

class _CompleteOrderIntentDescriptor
    implements ZorphyIntentDescriptor<CompleteOrderIntent> {
  const _CompleteOrderIntentDescriptor._();

  String get intentName => r'CompleteOrderIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<CompleteOrderIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<CompleteOrderIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return CompleteOrderIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class CompleteOrderIntentMockData {
  CompleteOrderIntentMockData._();

  static CompleteOrderIntent single({int seed = 0, int depth = 0}) {
    return CompleteOrderIntent(
      checkoutId: 'checkoutid-${seed}',
      idempotencyKey: 'idempotencykey-${seed}',
    );
  }

  static CompleteOrderIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CompleteOrderIntent> list({int count = 10}) {
    return List<CompleteOrderIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CompleteOrderIntentWireFixtures {
  CompleteOrderIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CompleteOrderIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('checkoutId'));
    maps.add(Map<String, Object?>.of(base)..['checkoutId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('idempotencyKey'));
    maps.add(Map<String, Object?>.of(base)..['idempotencyKey'] = 12345);
    return maps;
  }
}

final class CompleteOrderIntentWireCodecs {
  CompleteOrderIntentWireCodecs._();

  static final ZorphyWireCodecTable<CompleteOrderIntent> table =
      ZorphyWireCodecTable<CompleteOrderIntent>(
        <ZorphyWireCodecEntry<CompleteOrderIntent>>[
          ZorphyWireCodecEntry<CompleteOrderIntent>(
            typeName: 'complete_order_intent',
            matches: (Object? value) => value is CompleteOrderIntent,
            encode: (CompleteOrderIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                CompleteOrderIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
