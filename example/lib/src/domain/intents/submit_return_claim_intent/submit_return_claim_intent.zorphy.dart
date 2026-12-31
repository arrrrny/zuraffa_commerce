// dart format width=80
part of 'submit_return_claim_intent.dart';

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

/// Typed lenses over [SubmitReturnClaimIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SubmitReturnClaimIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SubmitReturnClaimIntentLenses {
  const SubmitReturnClaimIntentLenses();

  ZorphyLens<SubmitReturnClaimIntent, String> get orderId =>
      const ZorphyLens<SubmitReturnClaimIntent, String>(
        path: SubmitReturnClaimIntent.orderIdPointer,
        get: _getOrderId,
        set: _setOrderId,
      );

  static String _getOrderId(SubmitReturnClaimIntent root) => root.orderId;

  static SubmitReturnClaimIntent _setOrderId(
    SubmitReturnClaimIntent root,
    String value,
  ) => root.copyWith(orderId: value);

  ZorphyLens<SubmitReturnClaimIntent, String> get reason =>
      const ZorphyLens<SubmitReturnClaimIntent, String>(
        path: SubmitReturnClaimIntent.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static String _getReason(SubmitReturnClaimIntent root) => root.reason;

  static SubmitReturnClaimIntent _setReason(
    SubmitReturnClaimIntent root,
    String value,
  ) => root.copyWith(reason: value);
}

final class SubmitReturnClaimIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  SubmitReturnClaimIntent({required this.orderId, required this.reason});

  final String orderId;

  final String reason;

  static const ZorphyIntentDescriptor<SubmitReturnClaimIntent> descriptor =
      _SubmitReturnClaimIntentDescriptor._();

  static const SubmitReturnClaimIntentLenses lenses =
      SubmitReturnClaimIntentLenses();

  static const String orderIdPointer = '/orderId';

  static const String reasonPointer = '/reason';

  static ZorphyBoundaryResult<SubmitReturnClaimIntent> fromWire(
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
      return BoundaryErr<SubmitReturnClaimIntent>(
        targetType: 'SubmitReturnClaimIntent',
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
    if (tag != 'submit_return_claim_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'submit_return_claim_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'orderId', 'reason', 'kind'}.contains(key)) {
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
    final Object? raw_orderId = rawMap['orderId'];
    final String? _orderId = _boundaryAs<String>(
      raw_orderId,
      '/orderId',
      violations,
    );
    final Object? raw_reason = rawMap['reason'];
    final String? _reason = _boundaryAs<String>(
      raw_reason,
      '/reason',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SubmitReturnClaimIntent>(
        targetType: 'SubmitReturnClaimIntent',
        violations: violations,
      );
    }
    return BoundaryOk<SubmitReturnClaimIntent>(
      SubmitReturnClaimIntent(orderId: _orderId!, reason: _reason!),
    );
  }

  String get intentName => r'SubmitReturnClaimIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'submit_return_claim_intent',
      'orderId': this.orderId,
      'reason': this.reason,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'orderId': this.orderId,
    'reason': this.reason,
  });

  SubmitReturnClaimIntentCopyWith get copyWith =>
      _SubmitReturnClaimIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is SubmitReturnClaimIntent &&
        this.orderId == other.orderId &&
        this.reason == other.reason;
  }

  @override
  int get hashCode => Object.hashAll([orderId, reason]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SubmitReturnClaimIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SubmitReturnClaimIntent, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderIdPointer => ZorphyLens<SubmitReturnClaimIntent, Object?>(
        path: orderIdPointer,
        get: (root) => root.orderId,
        set: (root, value) => root.copyWith(orderId: value as String),
      ),
      reasonPointer => ZorphyLens<SubmitReturnClaimIntent, Object?>(
        path: reasonPointer,
        get: (root) => root.reason,
        set: (root, value) => root.copyWith(reason: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SubmitReturnClaimIntentCopyWith {
  SubmitReturnClaimIntent call({String? orderId, String? reason});
}

final class _SubmitReturnClaimIntentCopyWith
    implements SubmitReturnClaimIntentCopyWith {
  const _SubmitReturnClaimIntentCopyWith(this._value);

  final SubmitReturnClaimIntent _value;

  @override
  SubmitReturnClaimIntent call({Object? orderId, Object? reason}) {
    _value;
    return SubmitReturnClaimIntent(
      orderId: orderId == null ? _value.orderId : orderId as String,
      reason: reason == null ? _value.reason : reason as String,
    );
  }
}

class _SubmitReturnClaimIntentDescriptor
    implements ZorphyIntentDescriptor<SubmitReturnClaimIntent> {
  const _SubmitReturnClaimIntentDescriptor._();

  String get intentName => r'SubmitReturnClaimIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<SubmitReturnClaimIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<SubmitReturnClaimIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return SubmitReturnClaimIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class SubmitReturnClaimIntentMockData {
  SubmitReturnClaimIntentMockData._();

  static SubmitReturnClaimIntent single({int seed = 0, int depth = 0}) {
    return SubmitReturnClaimIntent(
      orderId: 'orderid-${seed}',
      reason: 'reason-${seed}',
    );
  }

  static SubmitReturnClaimIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SubmitReturnClaimIntent> list({int count = 10}) {
    return List<SubmitReturnClaimIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SubmitReturnClaimIntentWireFixtures {
  SubmitReturnClaimIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SubmitReturnClaimIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderId'));
    maps.add(Map<String, Object?>.of(base)..['orderId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('reason'));
    maps.add(Map<String, Object?>.of(base)..['reason'] = 12345);
    return maps;
  }
}

final class SubmitReturnClaimIntentWireCodecs {
  SubmitReturnClaimIntentWireCodecs._();

  static final ZorphyWireCodecTable<SubmitReturnClaimIntent> table =
      ZorphyWireCodecTable<SubmitReturnClaimIntent>(
        <ZorphyWireCodecEntry<SubmitReturnClaimIntent>>[
          ZorphyWireCodecEntry<SubmitReturnClaimIntent>(
            typeName: 'submit_return_claim_intent',
            matches: (Object? value) => value is SubmitReturnClaimIntent,
            encode: (SubmitReturnClaimIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                SubmitReturnClaimIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
