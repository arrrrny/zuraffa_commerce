// dart format width=80
part of 'browse_collection_intent.dart';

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

/// Typed lenses over [BrowseCollectionIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `BrowseCollectionIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class BrowseCollectionIntentLenses {
  const BrowseCollectionIntentLenses();

  ZorphyLens<BrowseCollectionIntent, String> get collectionId =>
      const ZorphyLens<BrowseCollectionIntent, String>(
        path: BrowseCollectionIntent.collectionIdPointer,
        get: _getCollectionId,
        set: _setCollectionId,
      );

  static String _getCollectionId(BrowseCollectionIntent root) =>
      root.collectionId;

  static BrowseCollectionIntent _setCollectionId(
    BrowseCollectionIntent root,
    String value,
  ) => root.copyWith(collectionId: value);
}

final class BrowseCollectionIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  BrowseCollectionIntent({required this.collectionId});

  final String collectionId;

  static const ZorphyIntentDescriptor<BrowseCollectionIntent> descriptor =
      _BrowseCollectionIntentDescriptor._();

  static const BrowseCollectionIntentLenses lenses =
      BrowseCollectionIntentLenses();

  static const String collectionIdPointer = '/collectionId';

  static ZorphyBoundaryResult<BrowseCollectionIntent> fromWire(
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
      return BoundaryErr<BrowseCollectionIntent>(
        targetType: 'BrowseCollectionIntent',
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
    if (tag != 'browse_collection_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'browse_collection_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'collectionId', 'kind'}.contains(key)) {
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
    final Object? raw_collectionId = rawMap['collectionId'];
    final String? _collectionId = _boundaryAs<String>(
      raw_collectionId,
      '/collectionId',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<BrowseCollectionIntent>(
        targetType: 'BrowseCollectionIntent',
        violations: violations,
      );
    }
    return BoundaryOk<BrowseCollectionIntent>(
      BrowseCollectionIntent(collectionId: _collectionId!),
    );
  }

  String get intentName => r'BrowseCollectionIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'browse_collection_intent',
      'collectionId': this.collectionId,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'collectionId': this.collectionId,
  });

  BrowseCollectionIntentCopyWith get copyWith =>
      _BrowseCollectionIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is BrowseCollectionIntent &&
        this.collectionId == other.collectionId;
  }

  @override
  int get hashCode => Object.hashAll([collectionId]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [BrowseCollectionIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<BrowseCollectionIntent, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      collectionIdPointer => ZorphyLens<BrowseCollectionIntent, Object?>(
        path: collectionIdPointer,
        get: (root) => root.collectionId,
        set: (root, value) => root.copyWith(collectionId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class BrowseCollectionIntentCopyWith {
  BrowseCollectionIntent call({String? collectionId});
}

final class _BrowseCollectionIntentCopyWith
    implements BrowseCollectionIntentCopyWith {
  const _BrowseCollectionIntentCopyWith(this._value);

  final BrowseCollectionIntent _value;

  @override
  BrowseCollectionIntent call({Object? collectionId}) {
    _value;
    return BrowseCollectionIntent(
      collectionId: collectionId == null
          ? _value.collectionId
          : collectionId as String,
    );
  }
}

class _BrowseCollectionIntentDescriptor
    implements ZorphyIntentDescriptor<BrowseCollectionIntent> {
  const _BrowseCollectionIntentDescriptor._();

  String get intentName => r'BrowseCollectionIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<BrowseCollectionIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<BrowseCollectionIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return BrowseCollectionIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class BrowseCollectionIntentMockData {
  BrowseCollectionIntentMockData._();

  static BrowseCollectionIntent single({int seed = 0, int depth = 0}) {
    return BrowseCollectionIntent(collectionId: 'collectionid-${seed}');
  }

  static BrowseCollectionIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<BrowseCollectionIntent> list({int count = 10}) {
    return List<BrowseCollectionIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class BrowseCollectionIntentWireFixtures {
  BrowseCollectionIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return BrowseCollectionIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('collectionId'));
    maps.add(Map<String, Object?>.of(base)..['collectionId'] = 12345);
    return maps;
  }
}

final class BrowseCollectionIntentWireCodecs {
  BrowseCollectionIntentWireCodecs._();

  static final ZorphyWireCodecTable<BrowseCollectionIntent> table =
      ZorphyWireCodecTable<BrowseCollectionIntent>(
        <ZorphyWireCodecEntry<BrowseCollectionIntent>>[
          ZorphyWireCodecEntry<BrowseCollectionIntent>(
            typeName: 'browse_collection_intent',
            matches: (Object? value) => value is BrowseCollectionIntent,
            encode: (BrowseCollectionIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                BrowseCollectionIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
