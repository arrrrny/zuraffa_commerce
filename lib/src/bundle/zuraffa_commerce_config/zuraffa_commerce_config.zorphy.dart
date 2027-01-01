// dart format width=80
part of 'zuraffa_commerce_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ZuraffaCommerceConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZuraffaCommerceConfig({
    this.initialMarket = zfaDefaultMarket,
    this.vendureEndpoint,
  });

  const ZuraffaCommerceConfig.fromTrusted({
    this.initialMarket = zfaDefaultMarket,
    this.vendureEndpoint,
  });

  final ZfaMarketContext initialMarket;

  final Uri? vendureEndpoint;

  static const ZuraffaCommerceConfigLenses lenses =
      ZuraffaCommerceConfigLenses();

  static const ZorphyValueDescriptor<ZuraffaCommerceConfig> descriptor =
      _ZuraffaCommerceConfigDescriptor._();

  static const String initialMarketPointer = '/initialMarket';

  static const String vendureEndpointPointer = '/vendureEndpoint';

  ZuraffaCommerceConfigCopyWith get copyWith =>
      _ZuraffaCommerceConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZuraffaCommerceConfig &&
        this.initialMarket == other.initialMarket &&
        this.vendureEndpoint == other.vendureEndpoint;
  }

  @override
  int get hashCode => Object.hashAll([initialMarket, vendureEndpoint]);

  @override
  String toString() =>
      'ZuraffaCommerceConfig(initialMarket: ${initialMarket}, vendureEndpoint: ${vendureEndpoint})';

  static ZorphyBoundaryResult<ZuraffaCommerceConfig> fromWire(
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
      return BoundaryErr<ZuraffaCommerceConfig>(
        targetType: 'ZuraffaCommerceConfig',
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
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'initialMarket', 'vendureEndpoint'}.contains(key)) {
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
    final Object? raw_initialMarket = rawMap['initialMarket'];
    ZfaMarketContext? _initialMarket;
    if (rawMap.containsKey('initialMarket')) {
      final map_initialMarket = _boundaryObject(
        raw_initialMarket,
        initialMarketPointer,
        violations,
      );
      if (map_initialMarket != null) {
        ZfaMarketContext.fromWire(
          map_initialMarket,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _initialMarket = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, initialMarketPointer),
          ),
        );
      }
    }
    final Object? raw_vendureEndpoint = rawMap['vendureEndpoint'];
    Uri? _vendureEndpoint;
    if (raw_vendureEndpoint != null) {
      _vendureEndpoint = _boundaryUri(
        raw_vendureEndpoint,
        vendureEndpointPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZuraffaCommerceConfig>(
        targetType: 'ZuraffaCommerceConfig',
        violations: violations,
      );
    }
    return BoundaryOk<ZuraffaCommerceConfig>(
      ZuraffaCommerceConfig.fromTrusted(
        initialMarket: rawMap.containsKey('initialMarket')
            ? _initialMarket!
            : _zorphyDefault_initialMarket(),
        vendureEndpoint: _vendureEndpoint,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZuraffaCommerceConfig',
      );
    }
    final map = <String, Object?>{};
    map['initialMarket'] = this.initialMarket.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    final _vendureEndpoint = this.vendureEndpoint;
    if (_vendureEndpoint != null) {
      map['vendureEndpoint'] = _vendureEndpoint.toString();
    }
    return map;
  }

  static ZfaMarketContext _zorphyDefault_initialMarket() {
    return zfaDefaultMarket;
  }

  static ZorphyBoundaryResult<ZuraffaCommerceConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZuraffaCommerceConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZuraffaCommerceConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZuraffaCommerceConfig, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      initialMarketPointer => ZorphyLens<ZuraffaCommerceConfig, Object?>(
        path: initialMarketPointer,
        get: (root) => root.initialMarket,
        set: (root, value) =>
            root.copyWith(initialMarket: value as ZfaMarketContext),
      ),
      vendureEndpointPointer => ZorphyLens<ZuraffaCommerceConfig, Object?>(
        path: vendureEndpointPointer,
        get: (root) => root.vendureEndpoint,
        set: (root, value) => root.copyWith(vendureEndpoint: value as Uri?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZuraffaCommerceConfigCopyWith {
  ZuraffaCommerceConfig call({
    ZfaMarketContext? initialMarket,
    Object? vendureEndpoint = _sentinel,
  });
}

final class _ZuraffaCommerceConfigCopyWith
    implements ZuraffaCommerceConfigCopyWith {
  const _ZuraffaCommerceConfigCopyWith(this._value);

  final ZuraffaCommerceConfig _value;

  @override
  ZuraffaCommerceConfig call({
    Object? initialMarket,
    Object? vendureEndpoint = _sentinel,
  }) {
    _value;
    return ZuraffaCommerceConfig.fromTrusted(
      initialMarket: initialMarket == null
          ? _value.initialMarket
          : initialMarket as ZfaMarketContext,
      vendureEndpoint: _zorphyCopyWithIdentical(vendureEndpoint, _sentinel)
          ? _value.vendureEndpoint
          : vendureEndpoint as Uri?,
    );
  }
}

class ZuraffaCommerceConfigMockData {
  ZuraffaCommerceConfigMockData._();

  static ZuraffaCommerceConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZuraffaCommerceConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZuraffaCommerceConfig.fromTrusted(
      initialMarket: ZfaMarketContextMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      vendureEndpoint: Uri.parse('https://example.com/${seed}'),
    );
  }

  static ZuraffaCommerceConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZuraffaCommerceConfig> list({int count = 10}) {
    return List<ZuraffaCommerceConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Uri? _boundaryUri(Object? value, String path, List<FieldViolation> violations) {
  if (value is Uri) {
    return value;
  }
  if (value is String) {
    final parsed = Uri.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Uri (String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ZuraffaCommerceConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZuraffaCommerceConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZuraffaCommerceConfigLenses {
  const ZuraffaCommerceConfigLenses();

  ZorphyLens<ZuraffaCommerceConfig, ZfaMarketContext> get initialMarket =>
      const ZorphyLens<ZuraffaCommerceConfig, ZfaMarketContext>(
        path: ZuraffaCommerceConfig.initialMarketPointer,
        get: _getInitialMarket,
        set: _setInitialMarket,
      );

  static ZfaMarketContext _getInitialMarket(ZuraffaCommerceConfig root) =>
      root.initialMarket;

  static ZuraffaCommerceConfig _setInitialMarket(
    ZuraffaCommerceConfig root,
    ZfaMarketContext value,
  ) => root.copyWith(initialMarket: value);

  ZorphyLens<ZuraffaCommerceConfig, Uri?> get vendureEndpoint =>
      const ZorphyLens<ZuraffaCommerceConfig, Uri?>(
        path: ZuraffaCommerceConfig.vendureEndpointPointer,
        get: _getVendureEndpoint,
        set: _setVendureEndpoint,
      );

  static Uri? _getVendureEndpoint(ZuraffaCommerceConfig root) =>
      root.vendureEndpoint;

  static ZuraffaCommerceConfig _setVendureEndpoint(
    ZuraffaCommerceConfig root,
    Uri? value,
  ) => root.copyWith(vendureEndpoint: value);
}

/// Typed field descriptors over [ZuraffaCommerceConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZuraffaCommerceConfigFields.all`.
abstract final class ZuraffaCommerceConfigFields {
  static const ZorphyField<ZuraffaCommerceConfig, ZfaMarketContext>
  initialMarket = ZorphyField<ZuraffaCommerceConfig, ZfaMarketContext>(
    name: 'initialMarket',
    jsonKey: 'initialMarket',
    pointer: ZuraffaCommerceConfig.initialMarketPointer,
    get: _getInitialMarket,
    set: _setInitialMarket,
  );

  static const ZorphyField<ZuraffaCommerceConfig, Uri?> vendureEndpoint =
      ZorphyField<ZuraffaCommerceConfig, Uri?>(
        name: 'vendureEndpoint',
        jsonKey: 'vendureEndpoint',
        pointer: ZuraffaCommerceConfig.vendureEndpointPointer,
        get: _getVendureEndpoint,
        set: _setVendureEndpoint,
      );

  static final List<ZorphyField<ZuraffaCommerceConfig, Object?>> all =
      List.unmodifiable([initialMarket.asObject, vendureEndpoint.asObject]);

  static ZfaMarketContext _getInitialMarket(ZuraffaCommerceConfig root) =>
      root.initialMarket;

  static ZuraffaCommerceConfig _setInitialMarket(
    ZuraffaCommerceConfig root,
    ZfaMarketContext value,
  ) => root.copyWith(initialMarket: value);

  static Uri? _getVendureEndpoint(ZuraffaCommerceConfig root) =>
      root.vendureEndpoint;

  static ZuraffaCommerceConfig _setVendureEndpoint(
    ZuraffaCommerceConfig root,
    Uri? value,
  ) => root.copyWith(vendureEndpoint: value);
}

/// The reflection-free value descriptor for [ZuraffaCommerceConfig] (arrrrny/zorphy#1167).
final class _ZuraffaCommerceConfigDescriptor
    implements ZorphyValueDescriptor<ZuraffaCommerceConfig> {
  const _ZuraffaCommerceConfigDescriptor._();

  String get typeName {
    return 'ZuraffaCommerceConfig';
  }

  List<Field<ZuraffaCommerceConfig, Object?>> get fields {
    return [
      Field<ZuraffaCommerceConfig, Object?>(
        'initialMarket',
        (entity) => entity.initialMarket,
        (entity, value) =>
            entity.copyWith(initialMarket: value as ZfaMarketContext),
      ),
      Field<ZuraffaCommerceConfig, Object?>(
        'vendureEndpoint',
        (entity) => entity.vendureEndpoint,
        (entity, value) => entity.copyWith(vendureEndpoint: value as Uri?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZuraffaCommerceConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZuraffaCommerceConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZuraffaCommerceConfig.fromWire(raw, mode: mode);
  }

  Field<ZuraffaCommerceConfig, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
