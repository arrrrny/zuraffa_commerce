// dart format width=80
part of 'promo_rule.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class PromoRule
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const PromoRule.fromTrusted({
    required this.ruleId,
    required this.source,
    required this.regionCode,
    this.lastOutcome,
    this.lastComputedTotalMinor,
  });

  final String ruleId;

  final String source;

  final String regionCode;

  final String? lastOutcome;

  final int? lastComputedTotalMinor;

  static const PromoRuleLenses lenses = PromoRuleLenses();

  static const ZorphySingleKeyDescriptor<PromoRule> descriptor =
      _PromoRuleDescriptor._();

  static const String ruleIdPointer = '/ruleId';

  static const String sourcePointer = '/source';

  static const String regionCodePointer = '/regionCode';

  static const String lastOutcomePointer = '/lastOutcome';

  static const String lastComputedTotalMinorPointer = '/lastComputedTotalMinor';

  PromoRuleCopyWith get copyWith => _PromoRuleCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PromoRule &&
        this.ruleId == other.ruleId &&
        this.source == other.source &&
        this.regionCode == other.regionCode &&
        this.lastOutcome == other.lastOutcome &&
        this.lastComputedTotalMinor == other.lastComputedTotalMinor;
  }

  @override
  int get hashCode => Object.hashAll([
    ruleId,
    source,
    regionCode,
    lastOutcome,
    lastComputedTotalMinor,
  ]);

  @override
  String toString() =>
      'PromoRule(ruleId: ${ruleId}, source: ${source}, regionCode: ${regionCode}, lastOutcome: ${lastOutcome}, lastComputedTotalMinor: ${lastComputedTotalMinor})';

  String get principalKey => ruleId;

  static ZorphyBoundaryResult<PromoRule> fromWire(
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
      return BoundaryErr<PromoRule>(
        targetType: 'PromoRule',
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
        if (!<String>{
          'ruleId',
          'source',
          'regionCode',
          'lastOutcome',
          'lastComputedTotalMinor',
        }.contains(key)) {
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
    final Object? raw_ruleId = rawMap['ruleId'];
    final String? _ruleId = _boundaryAs<String>(
      raw_ruleId,
      ruleIdPointer,
      violations,
    );
    final Object? raw_source = rawMap['source'];
    final String? _source = _boundaryAs<String>(
      raw_source,
      sourcePointer,
      violations,
    );
    final Object? raw_regionCode = rawMap['regionCode'];
    final String? _regionCode = _boundaryAs<String>(
      raw_regionCode,
      regionCodePointer,
      violations,
    );
    final Object? raw_lastOutcome = rawMap['lastOutcome'];
    String? _lastOutcome;
    if (raw_lastOutcome != null) {
      _lastOutcome = _boundaryAs<String>(
        raw_lastOutcome,
        lastOutcomePointer,
        violations,
      );
    }
    final Object? raw_lastComputedTotalMinor = rawMap['lastComputedTotalMinor'];
    int? _lastComputedTotalMinor;
    if (raw_lastComputedTotalMinor != null) {
      _lastComputedTotalMinor = _boundaryAs<int>(
        raw_lastComputedTotalMinor,
        lastComputedTotalMinorPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PromoRule>(
        targetType: 'PromoRule',
        violations: violations,
      );
    }
    return BoundaryOk<PromoRule>(
      PromoRule.fromTrusted(
        ruleId: _ruleId!,
        source: _source!,
        regionCode: _regionCode!,
        lastOutcome: _lastOutcome,
        lastComputedTotalMinor: _lastComputedTotalMinor,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PromoRule',
      );
    }
    final map = <String, Object?>{};
    map['ruleId'] = this.ruleId;
    map['source'] = this.source;
    map['regionCode'] = this.regionCode;
    final _lastOutcome = this.lastOutcome;
    if (_lastOutcome != null) {
      map['lastOutcome'] = _lastOutcome;
    }
    final _lastComputedTotalMinor = this.lastComputedTotalMinor;
    if (_lastComputedTotalMinor != null) {
      map['lastComputedTotalMinor'] = _lastComputedTotalMinor;
    }
    return map;
  }

  static ZorphyBoundaryResult<PromoRule> fromJson(Map<String, dynamic> json) {
    return PromoRule.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PromoRule].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PromoRule, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      ruleIdPointer => ZorphyLens<PromoRule, Object?>(
        path: ruleIdPointer,
        get: (root) => root.ruleId,
        set: (root, value) => root.copyWith(ruleId: value as String),
      ),
      sourcePointer => ZorphyLens<PromoRule, Object?>(
        path: sourcePointer,
        get: (root) => root.source,
        set: (root, value) => root.copyWith(source: value as String),
      ),
      regionCodePointer => ZorphyLens<PromoRule, Object?>(
        path: regionCodePointer,
        get: (root) => root.regionCode,
        set: (root, value) => root.copyWith(regionCode: value as String),
      ),
      lastOutcomePointer => ZorphyLens<PromoRule, Object?>(
        path: lastOutcomePointer,
        get: (root) => root.lastOutcome,
        set: (root, value) => root.copyWith(lastOutcome: value as String?),
      ),
      lastComputedTotalMinorPointer => ZorphyLens<PromoRule, Object?>(
        path: lastComputedTotalMinorPointer,
        get: (root) => root.lastComputedTotalMinor,
        set: (root, value) =>
            root.copyWith(lastComputedTotalMinor: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class PromoRuleCopyWith {
  PromoRule call({
    String? ruleId,
    String? source,
    String? regionCode,
    Object? lastOutcome = _sentinel,
    Object? lastComputedTotalMinor = _sentinel,
  });
}

final class _PromoRuleCopyWith implements PromoRuleCopyWith {
  const _PromoRuleCopyWith(this._value);

  final PromoRule _value;

  @override
  PromoRule call({
    Object? ruleId,
    Object? source,
    Object? regionCode,
    Object? lastOutcome = _sentinel,
    Object? lastComputedTotalMinor = _sentinel,
  }) {
    _value;
    return PromoRule.fromTrusted(
      ruleId: ruleId == null ? _value.ruleId : ruleId as String,
      source: source == null ? _value.source : source as String,
      regionCode: regionCode == null ? _value.regionCode : regionCode as String,
      lastOutcome: _zorphyCopyWithIdentical(lastOutcome, _sentinel)
          ? _value.lastOutcome
          : lastOutcome as String?,
      lastComputedTotalMinor:
          _zorphyCopyWithIdentical(lastComputedTotalMinor, _sentinel)
          ? _value.lastComputedTotalMinor
          : lastComputedTotalMinor as int?,
    );
  }
}

final class PromoRulePatch implements ZorphyPatch<PromoRule> {
  PromoRulePatch({
    PatchValue<String> ruleId = const PatchValue.unchanged(),
    PatchValue<String> source = const PatchValue.unchanged(),
    PatchValue<String> regionCode = const PatchValue.unchanged(),
    PatchValue<String?> lastOutcome = const PatchValue.unchanged(),
    PatchValue<int?> lastComputedTotalMinor = const PatchValue.unchanged(),
  }) : ruleId = ruleId,
       source = source,
       regionCode = regionCode,
       lastOutcome = lastOutcome,
       lastComputedTotalMinor = lastComputedTotalMinor;

  final PatchValue<String> ruleId;

  final PatchValue<String> source;

  final PatchValue<String> regionCode;

  final PatchValue<String?> lastOutcome;

  final PatchValue<int?> lastComputedTotalMinor;

  PromoRulePatch withRuleId(String value) {
    return PromoRulePatch(
      ruleId: PatchValue.set(value),
      source: this.source,
      regionCode: this.regionCode,
      lastOutcome: this.lastOutcome,
      lastComputedTotalMinor: this.lastComputedTotalMinor,
    );
  }

  PromoRulePatch withSource(String value) {
    return PromoRulePatch(
      ruleId: this.ruleId,
      source: PatchValue.set(value),
      regionCode: this.regionCode,
      lastOutcome: this.lastOutcome,
      lastComputedTotalMinor: this.lastComputedTotalMinor,
    );
  }

  PromoRulePatch withRegionCode(String value) {
    return PromoRulePatch(
      ruleId: this.ruleId,
      source: this.source,
      regionCode: PatchValue.set(value),
      lastOutcome: this.lastOutcome,
      lastComputedTotalMinor: this.lastComputedTotalMinor,
    );
  }

  PromoRulePatch withLastOutcome(String? value) {
    return PromoRulePatch(
      ruleId: this.ruleId,
      source: this.source,
      regionCode: this.regionCode,
      lastOutcome: PatchValue.set(value),
      lastComputedTotalMinor: this.lastComputedTotalMinor,
    );
  }

  PromoRulePatch withLastComputedTotalMinor(int? value) {
    return PromoRulePatch(
      ruleId: this.ruleId,
      source: this.source,
      regionCode: this.regionCode,
      lastOutcome: this.lastOutcome,
      lastComputedTotalMinor: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return ruleId.isUnchanged &&
        source.isUnchanged &&
        regionCode.isUnchanged &&
        lastOutcome.isUnchanged &&
        lastComputedTotalMinor.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.ruleId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromoRule.ruleIdPointer
            : '${PromoRule.ruleIdPointer}$pointer',
      );
    }
    for (final pointer in this.source.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromoRule.sourcePointer
            : '${PromoRule.sourcePointer}$pointer',
      );
    }
    for (final pointer in this.regionCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromoRule.regionCodePointer
            : '${PromoRule.regionCodePointer}$pointer',
      );
    }
    for (final pointer in this.lastOutcome.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromoRule.lastOutcomePointer
            : '${PromoRule.lastOutcomePointer}$pointer',
      );
    }
    for (final pointer in this.lastComputedTotalMinor.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PromoRule.lastComputedTotalMinorPointer
            : '${PromoRule.lastComputedTotalMinorPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  PromoRule apply(covariant PromoRule target) {
    if (isEmpty) return target;
    return target.copyWith(
      ruleId: this.ruleId.isUnchanged ? target.ruleId : this.ruleId.valueOrNull,
      source: this.source.isUnchanged ? target.source : this.source.valueOrNull,
      regionCode: this.regionCode.isUnchanged
          ? target.regionCode
          : this.regionCode.valueOrNull,
      lastOutcome: this.lastOutcome.isUnchanged
          ? target.lastOutcome
          : this.lastOutcome.valueOrNull,
      lastComputedTotalMinor: this.lastComputedTotalMinor.isUnchanged
          ? target.lastComputedTotalMinor
          : this.lastComputedTotalMinor.valueOrNull,
    );
  }

  @override
  PromoRulePatch compose(ZorphyPatch<PromoRule> next) {
    if (next.isEmpty) return this;
    if (next is! PromoRulePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'PromoRulePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return PromoRulePatch(
      ruleId: next.ruleId.isUnchanged ? this.ruleId : next.ruleId,
      source: next.source.isUnchanged ? this.source : next.source,
      regionCode: next.regionCode.isUnchanged
          ? this.regionCode
          : next.regionCode,
      lastOutcome: next.lastOutcome.isUnchanged
          ? this.lastOutcome
          : next.lastOutcome,
      lastComputedTotalMinor: next.lastComputedTotalMinor.isUnchanged
          ? this.lastComputedTotalMinor
          : next.lastComputedTotalMinor,
    );
  }

  @override
  PromoRulePatch invert(PromoRule before) {
    return PromoRulePatch(
      ruleId: this.ruleId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.ruleId),
      source: this.source.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.source),
      regionCode: this.regionCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.regionCode),
      lastOutcome: this.lastOutcome.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lastOutcome),
      lastComputedTotalMinor: this.lastComputedTotalMinor.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lastComputedTotalMinor),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.ruleId.isSet) wire['ruleId'] = this.ruleId.valueOrNull;
    if (this.source.isSet) wire['source'] = this.source.valueOrNull;
    if (this.regionCode.isSet) wire['regionCode'] = this.regionCode.valueOrNull;
    if (this.lastOutcome.isSet)
      wire['lastOutcome'] = this.lastOutcome.valueOrNull;
    if (this.lastComputedTotalMinor.isSet)
      wire['lastComputedTotalMinor'] = this.lastComputedTotalMinor.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'PromoRule',
      'patchKind': 'PromoRule',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static PromoRulePatch diff(PromoRule previous, PromoRule next) {
    if (identical(previous, next)) return PromoRulePatch();
    final patch_ruleId = previous.ruleId != next.ruleId
        ? PatchValue<String>.set(next.ruleId)
        : const PatchValue<String>.unchanged();
    final patch_source = previous.source != next.source
        ? PatchValue<String>.set(next.source)
        : const PatchValue<String>.unchanged();
    final patch_regionCode = previous.regionCode != next.regionCode
        ? PatchValue<String>.set(next.regionCode)
        : const PatchValue<String>.unchanged();
    final patch_lastOutcome = previous.lastOutcome != next.lastOutcome
        ? PatchValue<String?>.set(next.lastOutcome)
        : const PatchValue<String?>.unchanged();
    final patch_lastComputedTotalMinor =
        previous.lastComputedTotalMinor != next.lastComputedTotalMinor
        ? PatchValue<int?>.set(next.lastComputedTotalMinor)
        : const PatchValue<int?>.unchanged();
    return PromoRulePatch(
      ruleId: patch_ruleId,
      source: patch_source,
      regionCode: patch_regionCode,
      lastOutcome: patch_lastOutcome,
      lastComputedTotalMinor: patch_lastComputedTotalMinor,
    );
  }

  static ZorphyBoundaryResult<PromoRulePatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? ruleIdValue;
    if (ops != null && ops.containsKey('ruleId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['ruleId'],
        '$prefix/ruleId',
        violations,
      );
      ruleIdValue = (() {
        final ruleIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/ruleId',
          violations,
        );
        return ruleIdDecoded == null
            ? null
            : PatchValue<String>.set(ruleIdDecoded);
      })();
    }
    PatchValue<String>? sourceValue;
    if (ops != null && ops.containsKey('source')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['source'],
        '$prefix/source',
        violations,
      );
      sourceValue = (() {
        final sourceDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/source',
          violations,
        );
        return sourceDecoded == null
            ? null
            : PatchValue<String>.set(sourceDecoded);
      })();
    }
    PatchValue<String>? regionCodeValue;
    if (ops != null && ops.containsKey('regionCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['regionCode'],
        '$prefix/regionCode',
        violations,
      );
      regionCodeValue = (() {
        final regionCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/regionCode',
          violations,
        );
        return regionCodeDecoded == null
            ? null
            : PatchValue<String>.set(regionCodeDecoded);
      })();
    }
    PatchValue<String?>? lastOutcomeValue;
    if (ops != null && ops.containsKey('lastOutcome')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lastOutcome'],
        '$prefix/lastOutcome',
        violations,
      );
      lastOutcomeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final lastOutcomeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/lastOutcome',
          violations,
        );
        return lastOutcomeDecoded == null
            ? null
            : PatchValue<String?>.set(lastOutcomeDecoded);
      })();
    }
    PatchValue<int?>? lastComputedTotalMinorValue;
    if (ops != null && ops.containsKey('lastComputedTotalMinor')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lastComputedTotalMinor'],
        '$prefix/lastComputedTotalMinor',
        violations,
      );
      lastComputedTotalMinorValue = (() {
        if (rawValue == null) return PatchValue<int?>.set(null);
        final lastComputedTotalMinorDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/lastComputedTotalMinor',
          violations,
        );
        return lastComputedTotalMinorDecoded == null
            ? null
            : PatchValue<int?>.set(lastComputedTotalMinorDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PromoRulePatch>(
        targetType: 'PromoRulePatch',
        violations: violations,
      );
    }
    return BoundaryOk<PromoRulePatch>(
      PromoRulePatch(
        ruleId: ruleIdValue ?? const PatchValue<String>.unchanged(),
        source: sourceValue ?? const PatchValue<String>.unchanged(),
        regionCode: regionCodeValue ?? const PatchValue<String>.unchanged(),
        lastOutcome: lastOutcomeValue ?? const PatchValue<String?>.unchanged(),
        lastComputedTotalMinor:
            lastComputedTotalMinorValue ?? const PatchValue<int?>.unchanged(),
      ),
    );
  }
}

class PromoRuleMockData {
  PromoRuleMockData._();

  static PromoRule single({int seed = 0, int depth = 0}) {
    return PromoRule.fromTrusted(
      ruleId: 'ruleid-${seed}',
      source: 'source-${seed}',
      regionCode: 'regioncode-${seed}',
      lastOutcome: 'lastoutcome-${seed}',
      lastComputedTotalMinor: seed % 97 + 52,
    );
  }

  static PromoRule? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PromoRule> list({int count = 10}) {
    return List<PromoRule>.generate(count, (index) => single(seed: index));
  }

  static PromoRulePatch samplePatch() {
    var patch = PromoRulePatch();
    patch = patch.withRuleId('ruleid-${0}');
    patch = patch.withSource('source-${0}');
    patch = patch.withRegionCode('regioncode-${0}');
    patch = patch.withLastOutcome('lastoutcome-${0}');
    patch = patch.withLastComputedTotalMinor(0 % 97 + 52);
    return patch;
  }
}

class PromoRuleWireFixtures {
  PromoRuleWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PromoRuleMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('ruleId'));
    maps.add(Map<String, Object?>.of(base)..['ruleId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('source'));
    maps.add(Map<String, Object?>.of(base)..['source'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('regionCode'));
    maps.add(Map<String, Object?>.of(base)..['regionCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['lastOutcome'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['lastComputedTotalMinor'] = 'not-an-int',
    );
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

/// Typed lenses over [PromoRule] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PromoRule.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PromoRuleLenses {
  const PromoRuleLenses();

  ZorphyLens<PromoRule, String> get ruleId =>
      const ZorphyLens<PromoRule, String>(
        path: PromoRule.ruleIdPointer,
        get: _getRuleId,
        set: _setRuleId,
      );

  static String _getRuleId(PromoRule root) => root.ruleId;

  static PromoRule _setRuleId(PromoRule root, String value) =>
      root.copyWith(ruleId: value);

  ZorphyLens<PromoRule, String> get source =>
      const ZorphyLens<PromoRule, String>(
        path: PromoRule.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static String _getSource(PromoRule root) => root.source;

  static PromoRule _setSource(PromoRule root, String value) =>
      root.copyWith(source: value);

  ZorphyLens<PromoRule, String> get regionCode =>
      const ZorphyLens<PromoRule, String>(
        path: PromoRule.regionCodePointer,
        get: _getRegionCode,
        set: _setRegionCode,
      );

  static String _getRegionCode(PromoRule root) => root.regionCode;

  static PromoRule _setRegionCode(PromoRule root, String value) =>
      root.copyWith(regionCode: value);

  ZorphyLens<PromoRule, String?> get lastOutcome =>
      const ZorphyLens<PromoRule, String?>(
        path: PromoRule.lastOutcomePointer,
        get: _getLastOutcome,
        set: _setLastOutcome,
      );

  static String? _getLastOutcome(PromoRule root) => root.lastOutcome;

  static PromoRule _setLastOutcome(PromoRule root, String? value) =>
      root.copyWith(lastOutcome: value);

  ZorphyLens<PromoRule, int?> get lastComputedTotalMinor =>
      const ZorphyLens<PromoRule, int?>(
        path: PromoRule.lastComputedTotalMinorPointer,
        get: _getLastComputedTotalMinor,
        set: _setLastComputedTotalMinor,
      );

  static int? _getLastComputedTotalMinor(PromoRule root) =>
      root.lastComputedTotalMinor;

  static PromoRule _setLastComputedTotalMinor(PromoRule root, int? value) =>
      root.copyWith(lastComputedTotalMinor: value);
}

/// Typed field descriptors over [PromoRule] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PromoRuleFields.all`.
abstract final class PromoRuleFields {
  static const ZorphyField<PromoRule, String> ruleId =
      ZorphyField<PromoRule, String>(
        name: 'ruleId',
        jsonKey: 'ruleId',
        pointer: PromoRule.ruleIdPointer,
        get: _getRuleId,
        set: _setRuleId,
      );

  static const ZorphyField<PromoRule, String> source =
      ZorphyField<PromoRule, String>(
        name: 'source',
        jsonKey: 'source',
        pointer: PromoRule.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static const ZorphyField<PromoRule, String> regionCode =
      ZorphyField<PromoRule, String>(
        name: 'regionCode',
        jsonKey: 'regionCode',
        pointer: PromoRule.regionCodePointer,
        get: _getRegionCode,
        set: _setRegionCode,
      );

  static const ZorphyField<PromoRule, String?> lastOutcome =
      ZorphyField<PromoRule, String?>(
        name: 'lastOutcome',
        jsonKey: 'lastOutcome',
        pointer: PromoRule.lastOutcomePointer,
        get: _getLastOutcome,
        set: _setLastOutcome,
      );

  static const ZorphyField<PromoRule, int?> lastComputedTotalMinor =
      ZorphyField<PromoRule, int?>(
        name: 'lastComputedTotalMinor',
        jsonKey: 'lastComputedTotalMinor',
        pointer: PromoRule.lastComputedTotalMinorPointer,
        get: _getLastComputedTotalMinor,
        set: _setLastComputedTotalMinor,
      );

  static final List<ZorphyField<PromoRule, Object?>> all = List.unmodifiable([
    ruleId.asObject,
    source.asObject,
    regionCode.asObject,
    lastOutcome.asObject,
    lastComputedTotalMinor.asObject,
  ]);

  static String _getRuleId(PromoRule root) => root.ruleId;

  static PromoRule _setRuleId(PromoRule root, String value) =>
      root.copyWith(ruleId: value);

  static String _getSource(PromoRule root) => root.source;

  static PromoRule _setSource(PromoRule root, String value) =>
      root.copyWith(source: value);

  static String _getRegionCode(PromoRule root) => root.regionCode;

  static PromoRule _setRegionCode(PromoRule root, String value) =>
      root.copyWith(regionCode: value);

  static String? _getLastOutcome(PromoRule root) => root.lastOutcome;

  static PromoRule _setLastOutcome(PromoRule root, String? value) =>
      root.copyWith(lastOutcome: value);

  static int? _getLastComputedTotalMinor(PromoRule root) =>
      root.lastComputedTotalMinor;

  static PromoRule _setLastComputedTotalMinor(PromoRule root, int? value) =>
      root.copyWith(lastComputedTotalMinor: value);
}

/// The reflection-free descriptor for [PromoRule] (issue #251).
final class _PromoRuleDescriptor
    implements
        ZorphySingleKeyDescriptor<PromoRule>,
        ZorphyPatchWireDecodable<PromoRule>,
        ZorphyKeyMapDigestible<PromoRule>,
        ZorphySingleKeyDigestible<PromoRule> {
  const _PromoRuleDescriptor._();

  String get typeName {
    return 'PromoRule';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<PromoRule, Object?>> get principalKeyFields {
    return [
      Field<PromoRule, Object?>(
        'ruleId',
        (entity) => entity.ruleId,
        (entity, value) => entity.copyWith(ruleId: value as String),
      ),
    ];
  }

  Field<PromoRule, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(PromoRule entity) {
    return <String, Object?>{'ruleId': entity.ruleId};
  }

  ZorphyBoundaryResult<void> validateKey(PromoRule entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'PromoRule',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(PromoRule entity) {
    return _keySegment('ruleId', entity.ruleId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'ruleId', 'expected String');
    }
    return _keySegment('ruleId', key);
  }

  Object? keyComponent(PromoRule entity, String field) {
    switch (field) {
      case 'ruleId':
        return entity.ruleId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['ruleId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: PromoRule.ruleIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'PromoRule',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<PromoRule, Object?>> get fields {
    return [
      Field<PromoRule, Object?>(
        'ruleId',
        (entity) => entity.ruleId,
        (entity, value) => entity.copyWith(ruleId: value as String),
      ),
      Field<PromoRule, Object?>(
        'source',
        (entity) => entity.source,
        (entity, value) => entity.copyWith(source: value as String),
      ),
      Field<PromoRule, Object?>(
        'regionCode',
        (entity) => entity.regionCode,
        (entity, value) => entity.copyWith(regionCode: value as String),
      ),
      Field<PromoRule, Object?>(
        'lastOutcome',
        (entity) => entity.lastOutcome,
        (entity, value) => entity.copyWith(lastOutcome: value as String?),
      ),
      Field<PromoRule, Object?>(
        'lastComputedTotalMinor',
        (entity) => entity.lastComputedTotalMinor,
        (entity, value) =>
            entity.copyWith(lastComputedTotalMinor: value as int?),
      ),
    ];
  }

  List<ZorphyIndex<PromoRule>> get indexes {
    return const <ZorphyIndex<PromoRule>>[];
  }

  ZorphyPatch<PromoRule> diff(PromoRule previous, PromoRule next) {
    return PromoRulePatch.diff(previous, next);
  }

  PromoRule applyPatch(PromoRule entity, ZorphyPatch<PromoRule> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(PromoRule entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PromoRule> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PromoRule.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<PromoRule>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return PromoRulePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<PromoRule>>>(
          (value) => BoundaryOk<ZorphyPatch<PromoRule>>(value),
          (error) => BoundaryErr<ZorphyPatch<PromoRule>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('ruleId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(PromoRule entity) {
    return entity.ruleId;
  }

  Field<PromoRule, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<PromoRule> a,
    ZorphyPatch<PromoRule> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<PromoRule> composePatches(
    ZorphyPatch<PromoRule> base,
    ZorphyPatch<PromoRule> next,
  ) {
    return base.compose(next);
  }
}
