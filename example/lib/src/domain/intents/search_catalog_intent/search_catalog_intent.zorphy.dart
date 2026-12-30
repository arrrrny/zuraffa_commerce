// dart format width=80
part of 'search_catalog_intent.dart';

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

/// Typed lenses over [SearchCatalogIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogIntentLenses {
  const SearchCatalogIntentLenses();

  ZorphyLens<SearchCatalogIntent, String> get term =>
      const ZorphyLens<SearchCatalogIntent, String>(
        path: SearchCatalogIntent.termPointer,
        get: _getTerm,
        set: _setTerm,
      );

  static String _getTerm(SearchCatalogIntent root) => root.term;

  static SearchCatalogIntent _setTerm(SearchCatalogIntent root, String value) =>
      root.copyWith(term: value);
}

final class SearchCatalogIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  SearchCatalogIntent({required this.term});

  final String term;

  static const ZorphyIntentDescriptor<SearchCatalogIntent> descriptor =
      _SearchCatalogIntentDescriptor._();

  static const SearchCatalogIntentLenses lenses = SearchCatalogIntentLenses();

  static const String termPointer = '/term';

  static ZorphyBoundaryResult<SearchCatalogIntent> fromWire(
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
      return BoundaryErr<SearchCatalogIntent>(
        targetType: 'SearchCatalogIntent',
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
    if (tag != 'search_catalog_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'search_catalog_intent',
          actual: _boundaryDescribe(tag),
        ),
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'term', 'kind'}.contains(key)) {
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
    final Object? raw_term = rawMap['term'];
    final String? _term = _boundaryAs<String>(raw_term, '/term', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogIntent>(
        targetType: 'SearchCatalogIntent',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogIntent>(SearchCatalogIntent(term: _term!));
  }

  String get intentName => r'SearchCatalogIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'search_catalog_intent',
      'term': this.term,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'term': this.term});

  SearchCatalogIntentCopyWith get copyWith =>
      _SearchCatalogIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is SearchCatalogIntent && this.term == other.term;
  }

  @override
  int get hashCode => Object.hashAll([term]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      termPointer => ZorphyLens<SearchCatalogIntent, Object?>(
        path: termPointer,
        get: (root) => root.term,
        set: (root, value) => root.copyWith(term: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogIntentCopyWith {
  SearchCatalogIntent call({String? term});
}

final class _SearchCatalogIntentCopyWith
    implements SearchCatalogIntentCopyWith {
  const _SearchCatalogIntentCopyWith(this._value);

  final SearchCatalogIntent _value;

  @override
  SearchCatalogIntent call({Object? term}) {
    _value;
    return SearchCatalogIntent(
      term: term == null ? _value.term : term as String,
    );
  }
}

class _SearchCatalogIntentDescriptor
    implements ZorphyIntentDescriptor<SearchCatalogIntent> {
  const _SearchCatalogIntentDescriptor._();

  String get intentName => r'SearchCatalogIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<SearchCatalogIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<SearchCatalogIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return SearchCatalogIntent.fromWire(raw);
  }
}

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
}

class SearchCatalogIntentMockData {
  SearchCatalogIntentMockData._();

  static SearchCatalogIntent single({int seed = 0, int depth = 0}) {
    return SearchCatalogIntent(term: 'term-${seed}');
  }

  static SearchCatalogIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogIntent> list({int count = 10}) {
    return List<SearchCatalogIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogIntentWireFixtures {
  SearchCatalogIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('term'));
    maps.add(Map<String, Object?>.of(base)..['term'] = 12345);
    return maps;
  }
}

final class SearchCatalogIntentWireCodecs {
  SearchCatalogIntentWireCodecs._();

  static final ZorphyWireCodecTable<SearchCatalogIntent> table =
      ZorphyWireCodecTable<SearchCatalogIntent>(
        <ZorphyWireCodecEntry<SearchCatalogIntent>>[
          ZorphyWireCodecEntry<SearchCatalogIntent>(
            typeName: 'search_catalog_intent',
            matches: (Object? value) => value is SearchCatalogIntent,
            encode: (SearchCatalogIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                SearchCatalogIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
