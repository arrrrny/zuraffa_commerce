// dart format width=80
part of 'switch_profile_intent.dart';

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

/// Typed lenses over [SwitchProfileIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SwitchProfileIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SwitchProfileIntentLenses {
  const SwitchProfileIntentLenses();

  ZorphyLens<SwitchProfileIntent, String> get tenantId =>
      const ZorphyLens<SwitchProfileIntent, String>(
        path: SwitchProfileIntent.tenantIdPointer,
        get: _getTenantId,
        set: _setTenantId,
      );

  static String _getTenantId(SwitchProfileIntent root) => root.tenantId;

  static SwitchProfileIntent _setTenantId(
    SwitchProfileIntent root,
    String value,
  ) => root.copyWith(tenantId: value);

  ZorphyLens<SwitchProfileIntent, String> get customerId =>
      const ZorphyLens<SwitchProfileIntent, String>(
        path: SwitchProfileIntent.customerIdPointer,
        get: _getCustomerId,
        set: _setCustomerId,
      );

  static String _getCustomerId(SwitchProfileIntent root) => root.customerId;

  static SwitchProfileIntent _setCustomerId(
    SwitchProfileIntent root,
    String value,
  ) => root.copyWith(customerId: value);
}

final class SwitchProfileIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  SwitchProfileIntent({required this.tenantId, required this.customerId});

  final String tenantId;

  final String customerId;

  static const ZorphyIntentDescriptor<SwitchProfileIntent> descriptor =
      _SwitchProfileIntentDescriptor._();

  static const SwitchProfileIntentLenses lenses = SwitchProfileIntentLenses();

  static const String tenantIdPointer = '/tenantId';

  static const String customerIdPointer = '/customerId';

  static ZorphyBoundaryResult<SwitchProfileIntent> fromWire(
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
      return BoundaryErr<SwitchProfileIntent>(
        targetType: 'SwitchProfileIntent',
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
    if (tag != 'switch_profile_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'switch_profile_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'tenantId', 'customerId', 'kind'}.contains(key)) {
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
    final Object? raw_tenantId = rawMap['tenantId'];
    final String? _tenantId = _boundaryAs<String>(
      raw_tenantId,
      '/tenantId',
      violations,
    );
    final Object? raw_customerId = rawMap['customerId'];
    final String? _customerId = _boundaryAs<String>(
      raw_customerId,
      '/customerId',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SwitchProfileIntent>(
        targetType: 'SwitchProfileIntent',
        violations: violations,
      );
    }
    return BoundaryOk<SwitchProfileIntent>(
      SwitchProfileIntent(tenantId: _tenantId!, customerId: _customerId!),
    );
  }

  String get intentName => r'SwitchProfileIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'switch_profile_intent',
      'tenantId': this.tenantId,
      'customerId': this.customerId,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'tenantId': this.tenantId,
    'customerId': this.customerId,
  });

  SwitchProfileIntentCopyWith get copyWith =>
      _SwitchProfileIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is SwitchProfileIntent &&
        this.tenantId == other.tenantId &&
        this.customerId == other.customerId;
  }

  @override
  int get hashCode => Object.hashAll([tenantId, customerId]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SwitchProfileIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SwitchProfileIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      tenantIdPointer => ZorphyLens<SwitchProfileIntent, Object?>(
        path: tenantIdPointer,
        get: (root) => root.tenantId,
        set: (root, value) => root.copyWith(tenantId: value as String),
      ),
      customerIdPointer => ZorphyLens<SwitchProfileIntent, Object?>(
        path: customerIdPointer,
        get: (root) => root.customerId,
        set: (root, value) => root.copyWith(customerId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SwitchProfileIntentCopyWith {
  SwitchProfileIntent call({String? tenantId, String? customerId});
}

final class _SwitchProfileIntentCopyWith
    implements SwitchProfileIntentCopyWith {
  const _SwitchProfileIntentCopyWith(this._value);

  final SwitchProfileIntent _value;

  @override
  SwitchProfileIntent call({Object? tenantId, Object? customerId}) {
    _value;
    return SwitchProfileIntent(
      tenantId: tenantId == null ? _value.tenantId : tenantId as String,
      customerId: customerId == null ? _value.customerId : customerId as String,
    );
  }
}

class _SwitchProfileIntentDescriptor
    implements ZorphyIntentDescriptor<SwitchProfileIntent> {
  const _SwitchProfileIntentDescriptor._();

  String get intentName => r'SwitchProfileIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<SwitchProfileIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<SwitchProfileIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return SwitchProfileIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class SwitchProfileIntentMockData {
  SwitchProfileIntentMockData._();

  static SwitchProfileIntent single({int seed = 0, int depth = 0}) {
    return SwitchProfileIntent(
      tenantId: 'tenantid-${seed}',
      customerId: 'customerid-${seed}',
    );
  }

  static SwitchProfileIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SwitchProfileIntent> list({int count = 10}) {
    return List<SwitchProfileIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SwitchProfileIntentWireFixtures {
  SwitchProfileIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SwitchProfileIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('tenantId'));
    maps.add(Map<String, Object?>.of(base)..['tenantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('customerId'));
    maps.add(Map<String, Object?>.of(base)..['customerId'] = 12345);
    return maps;
  }
}

final class SwitchProfileIntentWireCodecs {
  SwitchProfileIntentWireCodecs._();

  static final ZorphyWireCodecTable<SwitchProfileIntent> table =
      ZorphyWireCodecTable<SwitchProfileIntent>(
        <ZorphyWireCodecEntry<SwitchProfileIntent>>[
          ZorphyWireCodecEntry<SwitchProfileIntent>(
            typeName: 'switch_profile_intent',
            matches: (Object? value) => value is SwitchProfileIntent,
            encode: (SwitchProfileIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                SwitchProfileIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
