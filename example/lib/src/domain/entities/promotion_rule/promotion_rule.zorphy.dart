// dart format width=80
part of 'promotion_rule.dart';

// ignore_for_file: type=lint
final class PromotionRule
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const PromotionRule.fromTrusted({
    required this.promoCode,
    required this.percentOff,
    required this.minSubtotal,
  });

  final String promoCode;

  final int percentOff;

  final ZfaMoney minSubtotal;

  static const PromotionRuleLenses lenses = PromotionRuleLenses();

  static const ZorphySingleKeyDescriptor<PromotionRule> descriptor =
      _PromotionRuleDescriptor._();

  static const String promoCodePointer = '/promoCode';

  static const String percentOffPointer = '/percentOff';

  static const String minSubtotalPointer = '/minSubtotal';

  PromotionRuleCopyWith get copyWith => _PromotionRuleCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PromotionRule &&
        this.promoCode == other.promoCode &&
        this.percentOff == other.percentOff &&
        this.minSubtotal == other.minSubtotal;
  }

  @override
  int get hashCode => Object.hashAll([promoCode, percentOff, minSubtotal]);

  @override
  String toString() =>
      'PromotionRule(promoCode: ${promoCode}, percentOff: ${percentOff}, minSubtotal: ${minSubtotal})';

  String get principalKey => promoCode;

  static ZorphyBoundaryResult<PromotionRule> fromWire(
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
      return BoundaryErr<PromotionRule>(
        targetType: 'PromotionRule',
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
        if (!<String>{'promoCode', 'percentOff', 'minSubtotal'}.contains(key)) {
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
    final Object? raw_promoCode = rawMap['promoCode'];
    final String? _promoCode = _boundaryAs<String>(
      raw_promoCode,
      promoCodePointer,
      violations,
    );
    final Object? raw_percentOff = rawMap['percentOff'];
    final int? _percentOff = _boundaryAs<int>(
      raw_percentOff,
      percentOffPointer,
      violations,
    );
    final Object? raw_minSubtotal = rawMap['minSubtotal'];
    ZfaMoney? _minSubtotal;
    final map_minSubtotal = _boundaryObject(
      raw_minSubtotal,
      minSubtotalPointer,
      violations,
    );
    if (map_minSubtotal != null) {
      ZfaMoney.fromWire(
        map_minSubtotal,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _minSubtotal = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, minSubtotalPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PromotionRule>(
        targetType: 'PromotionRule',
        violations: violations,
      );
    }
    return BoundaryOk<PromotionRule>(
      PromotionRule.fromTrusted(
        promoCode: _promoCode!,
        percentOff: _percentOff!,
        minSubtotal: _minSubtotal!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PromotionRule',
      );
    }
    final map = <String, Object?>{};
    map['promoCode'] = this.promoCode;
    map['percentOff'] = this.percentOff;
    map['minSubtotal'] = this.minSubtotal.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<PromotionRule> fromJson(
    Map<String, dynamic> json,
  ) {
    return PromotionRule.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PromotionRule].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PromotionRule, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      promoCodePointer => ZorphyLens<PromotionRule, Object?>(
        path: promoCodePointer,
        get: (root) => root.promoCode,
        set: (root, value) => root.copyWith(promoCode: value as String),
      ),
      percentOffPointer => ZorphyLens<PromotionRule, Object?>(
        path: percentOffPointer,
        get: (root) => root.percentOff,
        set: (root, value) => root.copyWith(percentOff: value as int),
      ),
      minSubtotalPointer => ZorphyLens<PromotionRule, Object?>(
        path: minSubtotalPointer,
        get: (root) => root.minSubtotal,
        set: (root, value) => root.copyWith(minSubtotal: value as ZfaMoney),
      ),
      _ => null,
    };
  }
}

abstract interface class PromotionRuleCopyWith {
  PromotionRule call({
    String? promoCode,
    int? percentOff,
    ZfaMoney? minSubtotal,
  });
}

final class _PromotionRuleCopyWith implements PromotionRuleCopyWith {
  const _PromotionRuleCopyWith(this._value);

  final PromotionRule _value;

  @override
  PromotionRule call({
    Object? promoCode,
    Object? percentOff,
    Object? minSubtotal,
  }) {
    _value;
    return PromotionRule.fromTrusted(
      promoCode: promoCode == null ? _value.promoCode : promoCode as String,
      percentOff: percentOff == null ? _value.percentOff : percentOff as int,
      minSubtotal: minSubtotal == null
          ? _value.minSubtotal
          : minSubtotal as ZfaMoney,
    );
  }
}

final class PromotionRulePatch implements ZorphyPatch<PromotionRule> {
  PromotionRulePatch({
    PatchValue<String> promoCode = const PatchValue.unchanged(),
    PatchValue<int> percentOff = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> minSubtotal = const PatchValue.unchanged(),
  }) : promoCode = promoCode,
       percentOff = percentOff,
       minSubtotal = minSubtotal;

  final PatchValue<String> promoCode;

  final PatchValue<int> percentOff;

  final PatchValue<ZfaMoney> minSubtotal;

  PromotionRulePatch withPromoCode(String value) {
    return PromotionRulePatch(
      promoCode: PatchValue.set(value),
      percentOff: this.percentOff,
      minSubtotal: this.minSubtotal,
    );
  }

  PromotionRulePatch withPercentOff(int value) {
    return PromotionRulePatch(
      promoCode: this.promoCode,
      percentOff: PatchValue.set(value),
      minSubtotal: this.minSubtotal,
    );
  }

  PromotionRulePatch withMinSubtotal(ZfaMoney value) {
    return PromotionRulePatch(
      promoCode: this.promoCode,
      percentOff: this.percentOff,
      minSubtotal: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return promoCode.isUnchanged &&
        percentOff.isUnchanged &&
        minSubtotal.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.promoCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromotionRule.promoCodePointer
            : '${PromotionRule.promoCodePointer}$pointer',
      );
    }
    for (final pointer in this.percentOff.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromotionRule.percentOffPointer
            : '${PromotionRule.percentOffPointer}$pointer',
      );
    }
    for (final pointer in this.minSubtotal.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromotionRule.minSubtotalPointer
            : '${PromotionRule.minSubtotalPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  PromotionRule apply(covariant PromotionRule target) {
    if (isEmpty) return target;
    return target.copyWith(
      promoCode: this.promoCode.isUnchanged
          ? target.promoCode
          : this.promoCode.valueOrNull,
      percentOff: this.percentOff.isUnchanged
          ? target.percentOff
          : this.percentOff.valueOrNull,
      minSubtotal: this.minSubtotal.isUnchanged
          ? target.minSubtotal
          : this.minSubtotal.valueOrNull,
    );
  }

  @override
  PromotionRulePatch compose(ZorphyPatch<PromotionRule> next) {
    if (next.isEmpty) return this;
    if (next is! PromotionRulePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'PromotionRulePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return PromotionRulePatch(
      promoCode: next.promoCode.isUnchanged ? this.promoCode : next.promoCode,
      percentOff: next.percentOff.isUnchanged
          ? this.percentOff
          : next.percentOff,
      minSubtotal: next.minSubtotal.isUnchanged
          ? this.minSubtotal
          : next.minSubtotal,
    );
  }

  @override
  PromotionRulePatch invert(PromotionRule before) {
    return PromotionRulePatch(
      promoCode: this.promoCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.promoCode),
      percentOff: this.percentOff.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.percentOff),
      minSubtotal: this.minSubtotal.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.minSubtotal),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.promoCode.isSet) wire['promoCode'] = this.promoCode.valueOrNull;
    if (this.percentOff.isSet) wire['percentOff'] = this.percentOff.valueOrNull;
    if (this.minSubtotal.isSet)
      wire['minSubtotal'] = this.minSubtotal.valueOrNull?.toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'PromotionRule',
      'patchKind': 'PromotionRule',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static PromotionRulePatch diff(PromotionRule previous, PromotionRule next) {
    if (identical(previous, next)) return PromotionRulePatch();
    final patch_promoCode = previous.promoCode != next.promoCode
        ? PatchValue<String>.set(next.promoCode)
        : const PatchValue<String>.unchanged();
    final patch_percentOff = previous.percentOff != next.percentOff
        ? PatchValue<int>.set(next.percentOff)
        : const PatchValue<int>.unchanged();
    final patch_minSubtotal = previous.minSubtotal != next.minSubtotal
        ? PatchValue<ZfaMoney>.set(next.minSubtotal)
        : const PatchValue<ZfaMoney>.unchanged();
    return PromotionRulePatch(
      promoCode: patch_promoCode,
      percentOff: patch_percentOff,
      minSubtotal: patch_minSubtotal,
    );
  }

  static ZorphyBoundaryResult<PromotionRulePatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? promoCodeValue;
    if (ops != null && ops.containsKey('promoCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['promoCode'],
        '$prefix/promoCode',
        violations,
      );
      promoCodeValue = (() {
        final promoCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/promoCode',
          violations,
        );
        return promoCodeDecoded == null
            ? null
            : PatchValue<String>.set(promoCodeDecoded);
      })();
    }
    PatchValue<int>? percentOffValue;
    if (ops != null && ops.containsKey('percentOff')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['percentOff'],
        '$prefix/percentOff',
        violations,
      );
      percentOffValue = (() {
        final percentOffDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/percentOff',
          violations,
        );
        return percentOffDecoded == null
            ? null
            : PatchValue<int>.set(percentOffDecoded);
      })();
    }
    PatchValue<ZfaMoney>? minSubtotalValue;
    if (ops != null && ops.containsKey('minSubtotal')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['minSubtotal'],
        '$prefix/minSubtotal',
        violations,
      );
      minSubtotalValue = (() {
        final minSubtotalDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/minSubtotal',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(map)
                    .fold<ZfaMoney?>((decoded) => decoded, (error) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(
                          error.violations,
                          '$prefix/minSubtotal',
                        ),
                      );
                      return null;
                    });
        })();
        return minSubtotalDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(minSubtotalDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PromotionRulePatch>(
        targetType: 'PromotionRulePatch',
        violations: violations,
      );
    }
    return BoundaryOk<PromotionRulePatch>(
      PromotionRulePatch(
        promoCode: promoCodeValue ?? const PatchValue<String>.unchanged(),
        percentOff: percentOffValue ?? const PatchValue<int>.unchanged(),
        minSubtotal: minSubtotalValue ?? const PatchValue<ZfaMoney>.unchanged(),
      ),
    );
  }
}

class PromotionRuleMockData {
  PromotionRuleMockData._();

  static PromotionRule single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'PromotionRuleMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return PromotionRule.fromTrusted(
      promoCode: 'promocode-${seed}',
      percentOff: seed % 97 + 266,
      minSubtotal: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static PromotionRule? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PromotionRule> list({int count = 10}) {
    return List<PromotionRule>.generate(count, (index) => single(seed: index));
  }

  static PromotionRulePatch samplePatch() {
    var patch = PromotionRulePatch();
    patch = patch.withPromoCode('promocode-${0}');
    patch = patch.withPercentOff(0 % 97 + 266);
    return patch;
  }
}

class PromotionRuleWireFixtures {
  PromotionRuleWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PromotionRuleMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('promoCode'));
    maps.add(Map<String, Object?>.of(base)..['promoCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('percentOff'));
    maps.add(Map<String, Object?>.of(base)..['percentOff'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('minSubtotal'));
    return maps;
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

/// Typed lenses over [PromotionRule] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PromotionRule.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PromotionRuleLenses {
  const PromotionRuleLenses();

  ZorphyLens<PromotionRule, String> get promoCode =>
      const ZorphyLens<PromotionRule, String>(
        path: PromotionRule.promoCodePointer,
        get: _getPromoCode,
        set: _setPromoCode,
      );

  static String _getPromoCode(PromotionRule root) => root.promoCode;

  static PromotionRule _setPromoCode(PromotionRule root, String value) =>
      root.copyWith(promoCode: value);

  ZorphyLens<PromotionRule, int> get percentOff =>
      const ZorphyLens<PromotionRule, int>(
        path: PromotionRule.percentOffPointer,
        get: _getPercentOff,
        set: _setPercentOff,
      );

  static int _getPercentOff(PromotionRule root) => root.percentOff;

  static PromotionRule _setPercentOff(PromotionRule root, int value) =>
      root.copyWith(percentOff: value);

  ZorphyLens<PromotionRule, ZfaMoney> get minSubtotal =>
      const ZorphyLens<PromotionRule, ZfaMoney>(
        path: PromotionRule.minSubtotalPointer,
        get: _getMinSubtotal,
        set: _setMinSubtotal,
      );

  static ZfaMoney _getMinSubtotal(PromotionRule root) => root.minSubtotal;

  static PromotionRule _setMinSubtotal(PromotionRule root, ZfaMoney value) =>
      root.copyWith(minSubtotal: value);
}

/// Typed field descriptors over [PromotionRule] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PromotionRuleFields.all`.
abstract final class PromotionRuleFields {
  static const ZorphyField<PromotionRule, String> promoCode =
      ZorphyField<PromotionRule, String>(
        name: 'promoCode',
        jsonKey: 'promoCode',
        pointer: PromotionRule.promoCodePointer,
        get: _getPromoCode,
        set: _setPromoCode,
      );

  static const ZorphyField<PromotionRule, int> percentOff =
      ZorphyField<PromotionRule, int>(
        name: 'percentOff',
        jsonKey: 'percentOff',
        pointer: PromotionRule.percentOffPointer,
        get: _getPercentOff,
        set: _setPercentOff,
      );

  static const ZorphyField<PromotionRule, ZfaMoney> minSubtotal =
      ZorphyField<PromotionRule, ZfaMoney>(
        name: 'minSubtotal',
        jsonKey: 'minSubtotal',
        pointer: PromotionRule.minSubtotalPointer,
        get: _getMinSubtotal,
        set: _setMinSubtotal,
      );

  static final List<ZorphyField<PromotionRule, Object?>> all =
      List.unmodifiable([
        promoCode.asObject,
        percentOff.asObject,
        minSubtotal.asObject,
      ]);

  static String _getPromoCode(PromotionRule root) => root.promoCode;

  static PromotionRule _setPromoCode(PromotionRule root, String value) =>
      root.copyWith(promoCode: value);

  static int _getPercentOff(PromotionRule root) => root.percentOff;

  static PromotionRule _setPercentOff(PromotionRule root, int value) =>
      root.copyWith(percentOff: value);

  static ZfaMoney _getMinSubtotal(PromotionRule root) => root.minSubtotal;

  static PromotionRule _setMinSubtotal(PromotionRule root, ZfaMoney value) =>
      root.copyWith(minSubtotal: value);
}

/// The reflection-free descriptor for [PromotionRule] (issue #251).
final class _PromotionRuleDescriptor
    implements
        ZorphySingleKeyDescriptor<PromotionRule>,
        ZorphyPatchWireDecodable<PromotionRule>,
        ZorphyKeyMapDigestible<PromotionRule>,
        ZorphySingleKeyDigestible<PromotionRule> {
  const _PromotionRuleDescriptor._();

  String get typeName {
    return 'PromotionRule';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<PromotionRule, Object?>> get principalKeyFields {
    return [
      Field<PromotionRule, Object?>(
        'promoCode',
        (entity) => entity.promoCode,
        (entity, value) => entity.copyWith(promoCode: value as String),
      ),
    ];
  }

  Field<PromotionRule, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(PromotionRule entity) {
    return <String, Object?>{'promoCode': entity.promoCode};
  }

  ZorphyBoundaryResult<void> validateKey(PromotionRule entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'PromotionRule',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(PromotionRule entity) {
    return _keySegment('promoCode', entity.promoCode);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'promoCode', 'expected String');
    }
    return _keySegment('promoCode', key);
  }

  Object? keyComponent(PromotionRule entity, String field) {
    switch (field) {
      case 'promoCode':
        return entity.promoCode;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['promoCode'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: PromotionRule.promoCodePointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'PromotionRule',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<PromotionRule, Object?>> get fields {
    return [
      Field<PromotionRule, Object?>(
        'promoCode',
        (entity) => entity.promoCode,
        (entity, value) => entity.copyWith(promoCode: value as String),
      ),
      Field<PromotionRule, Object?>(
        'percentOff',
        (entity) => entity.percentOff,
        (entity, value) => entity.copyWith(percentOff: value as int),
      ),
      Field<PromotionRule, Object?>(
        'minSubtotal',
        (entity) => entity.minSubtotal,
        (entity, value) => entity.copyWith(minSubtotal: value as ZfaMoney),
      ),
    ];
  }

  List<ZorphyIndex<PromotionRule>> get indexes {
    return const <ZorphyIndex<PromotionRule>>[];
  }

  ZorphyPatch<PromotionRule> diff(PromotionRule previous, PromotionRule next) {
    return PromotionRulePatch.diff(previous, next);
  }

  PromotionRule applyPatch(
    PromotionRule entity,
    ZorphyPatch<PromotionRule> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(PromotionRule entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PromotionRule> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PromotionRule.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<PromotionRule>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return PromotionRulePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<PromotionRule>>>(
          (value) => BoundaryOk<ZorphyPatch<PromotionRule>>(value),
          (error) => BoundaryErr<ZorphyPatch<PromotionRule>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('promoCode', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(PromotionRule entity) {
    return entity.promoCode;
  }

  Field<PromotionRule, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<PromotionRule> a,
    ZorphyPatch<PromotionRule> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<PromotionRule> composePatches(
    ZorphyPatch<PromotionRule> base,
    ZorphyPatch<PromotionRule> next,
  ) {
    return base.compose(next);
  }
}
