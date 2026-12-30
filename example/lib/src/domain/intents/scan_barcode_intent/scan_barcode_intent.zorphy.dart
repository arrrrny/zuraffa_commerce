// dart format width=80
part of 'scan_barcode_intent.dart';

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

/// Typed lenses over [ScanBarcodeIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ScanBarcodeIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ScanBarcodeIntentLenses {
  const ScanBarcodeIntentLenses();

  ZorphyLens<ScanBarcodeIntent, String> get sku =>
      const ZorphyLens<ScanBarcodeIntent, String>(
        path: ScanBarcodeIntent.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String _getSku(ScanBarcodeIntent root) => root.sku;

  static ScanBarcodeIntent _setSku(ScanBarcodeIntent root, String value) =>
      root.copyWith(sku: value);

  ZorphyLens<ScanBarcodeIntent, String> get scanResultId =>
      const ZorphyLens<ScanBarcodeIntent, String>(
        path: ScanBarcodeIntent.scanResultIdPointer,
        get: _getScanResultId,
        set: _setScanResultId,
      );

  static String _getScanResultId(ScanBarcodeIntent root) => root.scanResultId;

  static ScanBarcodeIntent _setScanResultId(
    ScanBarcodeIntent root,
    String value,
  ) => root.copyWith(scanResultId: value);
}

final class ScanBarcodeIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  ScanBarcodeIntent({required this.sku, required this.scanResultId});

  final String sku;

  final String scanResultId;

  static const ZorphyIntentDescriptor<ScanBarcodeIntent> descriptor =
      _ScanBarcodeIntentDescriptor._();

  static const ScanBarcodeIntentLenses lenses = ScanBarcodeIntentLenses();

  static const String skuPointer = '/sku';

  static const String scanResultIdPointer = '/scanResultId';

  static ZorphyBoundaryResult<ScanBarcodeIntent> fromWire(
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
      return BoundaryErr<ScanBarcodeIntent>(
        targetType: 'ScanBarcodeIntent',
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
    if (tag != 'scan_barcode_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'scan_barcode_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'sku', 'scanResultId', 'kind'}.contains(key)) {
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
    final Object? raw_sku = rawMap['sku'];
    final String? _sku = _boundaryAs<String>(raw_sku, '/sku', violations);
    final Object? raw_scanResultId = rawMap['scanResultId'];
    final String? _scanResultId = _boundaryAs<String>(
      raw_scanResultId,
      '/scanResultId',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ScanBarcodeIntent>(
        targetType: 'ScanBarcodeIntent',
        violations: violations,
      );
    }
    return BoundaryOk<ScanBarcodeIntent>(
      ScanBarcodeIntent(sku: _sku!, scanResultId: _scanResultId!),
    );
  }

  String get intentName => r'ScanBarcodeIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'scan_barcode_intent',
      'sku': this.sku,
      'scanResultId': this.scanResultId,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'sku': this.sku,
    'scanResultId': this.scanResultId,
  });

  ScanBarcodeIntentCopyWith get copyWith => _ScanBarcodeIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is ScanBarcodeIntent &&
        this.sku == other.sku &&
        this.scanResultId == other.scanResultId;
  }

  @override
  int get hashCode => Object.hashAll([sku, scanResultId]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ScanBarcodeIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ScanBarcodeIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      skuPointer => ZorphyLens<ScanBarcodeIntent, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      scanResultIdPointer => ZorphyLens<ScanBarcodeIntent, Object?>(
        path: scanResultIdPointer,
        get: (root) => root.scanResultId,
        set: (root, value) => root.copyWith(scanResultId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ScanBarcodeIntentCopyWith {
  ScanBarcodeIntent call({String? sku, String? scanResultId});
}

final class _ScanBarcodeIntentCopyWith implements ScanBarcodeIntentCopyWith {
  const _ScanBarcodeIntentCopyWith(this._value);

  final ScanBarcodeIntent _value;

  @override
  ScanBarcodeIntent call({Object? sku, Object? scanResultId}) {
    _value;
    return ScanBarcodeIntent(
      sku: sku == null ? _value.sku : sku as String,
      scanResultId: scanResultId == null
          ? _value.scanResultId
          : scanResultId as String,
    );
  }
}

class _ScanBarcodeIntentDescriptor
    implements ZorphyIntentDescriptor<ScanBarcodeIntent> {
  const _ScanBarcodeIntentDescriptor._();

  String get intentName => r'ScanBarcodeIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<ScanBarcodeIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<ScanBarcodeIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return ScanBarcodeIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class ScanBarcodeIntentMockData {
  ScanBarcodeIntentMockData._();

  static ScanBarcodeIntent single({int seed = 0, int depth = 0}) {
    return ScanBarcodeIntent(
      sku: 'sku-${seed}',
      scanResultId: 'scanresultid-${seed}',
    );
  }

  static ScanBarcodeIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ScanBarcodeIntent> list({int count = 10}) {
    return List<ScanBarcodeIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ScanBarcodeIntentWireFixtures {
  ScanBarcodeIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ScanBarcodeIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('scanResultId'));
    maps.add(Map<String, Object?>.of(base)..['scanResultId'] = 12345);
    return maps;
  }
}

final class ScanBarcodeIntentWireCodecs {
  ScanBarcodeIntentWireCodecs._();

  static final ZorphyWireCodecTable<ScanBarcodeIntent> table =
      ZorphyWireCodecTable<ScanBarcodeIntent>(
        <ZorphyWireCodecEntry<ScanBarcodeIntent>>[
          ZorphyWireCodecEntry<ScanBarcodeIntent>(
            typeName: 'scan_barcode_intent',
            matches: (Object? value) => value is ScanBarcodeIntent,
            encode: (ScanBarcodeIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ScanBarcodeIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
