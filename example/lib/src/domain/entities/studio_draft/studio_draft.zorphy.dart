// dart format width=80
part of 'studio_draft.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class StudioDraft
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const StudioDraft.fromTrusted({
    required this.draftId,
    required this.documentJson,
    required this.ruleSnippet,
    required this.valid,
    this.validationPath,
    this.lastValidTreeJson,
  });

  final String draftId;

  final String documentJson;

  final String ruleSnippet;

  final bool valid;

  final String? validationPath;

  final String? lastValidTreeJson;

  static const StudioDraftLenses lenses = StudioDraftLenses();

  static const ZorphySingleKeyDescriptor<StudioDraft> descriptor =
      _StudioDraftDescriptor._();

  static const String draftIdPointer = '/draftId';

  static const String documentJsonPointer = '/documentJson';

  static const String ruleSnippetPointer = '/ruleSnippet';

  static const String validPointer = '/valid';

  static const String validationPathPointer = '/validationPath';

  static const String lastValidTreeJsonPointer = '/lastValidTreeJson';

  StudioDraftCopyWith get copyWith => _StudioDraftCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StudioDraft &&
        this.draftId == other.draftId &&
        this.documentJson == other.documentJson &&
        this.ruleSnippet == other.ruleSnippet &&
        this.valid == other.valid &&
        this.validationPath == other.validationPath &&
        this.lastValidTreeJson == other.lastValidTreeJson;
  }

  @override
  int get hashCode => Object.hashAll([
    draftId,
    documentJson,
    ruleSnippet,
    valid,
    validationPath,
    lastValidTreeJson,
  ]);

  @override
  String toString() =>
      'StudioDraft(draftId: ${draftId}, documentJson: ${documentJson}, ruleSnippet: ${ruleSnippet}, valid: ${valid}, validationPath: ${validationPath}, lastValidTreeJson: ${lastValidTreeJson})';

  String get principalKey => draftId;

  static ZorphyBoundaryResult<StudioDraft> fromWire(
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
      return BoundaryErr<StudioDraft>(
        targetType: 'StudioDraft',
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
          'draftId',
          'documentJson',
          'ruleSnippet',
          'valid',
          'validationPath',
          'lastValidTreeJson',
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
    final Object? raw_draftId = rawMap['draftId'];
    final String? _draftId = _boundaryAs<String>(
      raw_draftId,
      draftIdPointer,
      violations,
    );
    final Object? raw_documentJson = rawMap['documentJson'];
    final String? _documentJson = _boundaryAs<String>(
      raw_documentJson,
      documentJsonPointer,
      violations,
    );
    final Object? raw_ruleSnippet = rawMap['ruleSnippet'];
    final String? _ruleSnippet = _boundaryAs<String>(
      raw_ruleSnippet,
      ruleSnippetPointer,
      violations,
    );
    final Object? raw_valid = rawMap['valid'];
    final bool? _valid = _boundaryAs<bool>(raw_valid, validPointer, violations);
    final Object? raw_validationPath = rawMap['validationPath'];
    String? _validationPath;
    if (raw_validationPath != null) {
      _validationPath = _boundaryAs<String>(
        raw_validationPath,
        validationPathPointer,
        violations,
      );
    }
    final Object? raw_lastValidTreeJson = rawMap['lastValidTreeJson'];
    String? _lastValidTreeJson;
    if (raw_lastValidTreeJson != null) {
      _lastValidTreeJson = _boundaryAs<String>(
        raw_lastValidTreeJson,
        lastValidTreeJsonPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<StudioDraft>(
        targetType: 'StudioDraft',
        violations: violations,
      );
    }
    return BoundaryOk<StudioDraft>(
      StudioDraft.fromTrusted(
        draftId: _draftId!,
        documentJson: _documentJson!,
        ruleSnippet: _ruleSnippet!,
        valid: _valid!,
        validationPath: _validationPath,
        lastValidTreeJson: _lastValidTreeJson,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StudioDraft',
      );
    }
    final map = <String, Object?>{};
    map['draftId'] = this.draftId;
    map['documentJson'] = this.documentJson;
    map['ruleSnippet'] = this.ruleSnippet;
    map['valid'] = this.valid;
    final _validationPath = this.validationPath;
    if (_validationPath != null) {
      map['validationPath'] = _validationPath;
    }
    final _lastValidTreeJson = this.lastValidTreeJson;
    if (_lastValidTreeJson != null) {
      map['lastValidTreeJson'] = _lastValidTreeJson;
    }
    return map;
  }

  static ZorphyBoundaryResult<StudioDraft> fromJson(Map<String, dynamic> json) {
    return StudioDraft.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StudioDraft].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StudioDraft, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      draftIdPointer => ZorphyLens<StudioDraft, Object?>(
        path: draftIdPointer,
        get: (root) => root.draftId,
        set: (root, value) => root.copyWith(draftId: value as String),
      ),
      documentJsonPointer => ZorphyLens<StudioDraft, Object?>(
        path: documentJsonPointer,
        get: (root) => root.documentJson,
        set: (root, value) => root.copyWith(documentJson: value as String),
      ),
      ruleSnippetPointer => ZorphyLens<StudioDraft, Object?>(
        path: ruleSnippetPointer,
        get: (root) => root.ruleSnippet,
        set: (root, value) => root.copyWith(ruleSnippet: value as String),
      ),
      validPointer => ZorphyLens<StudioDraft, Object?>(
        path: validPointer,
        get: (root) => root.valid,
        set: (root, value) => root.copyWith(valid: value as bool),
      ),
      validationPathPointer => ZorphyLens<StudioDraft, Object?>(
        path: validationPathPointer,
        get: (root) => root.validationPath,
        set: (root, value) => root.copyWith(validationPath: value as String?),
      ),
      lastValidTreeJsonPointer => ZorphyLens<StudioDraft, Object?>(
        path: lastValidTreeJsonPointer,
        get: (root) => root.lastValidTreeJson,
        set: (root, value) =>
            root.copyWith(lastValidTreeJson: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class StudioDraftCopyWith {
  StudioDraft call({
    String? draftId,
    String? documentJson,
    String? ruleSnippet,
    bool? valid,
    Object? validationPath = _sentinel,
    Object? lastValidTreeJson = _sentinel,
  });
}

final class _StudioDraftCopyWith implements StudioDraftCopyWith {
  const _StudioDraftCopyWith(this._value);

  final StudioDraft _value;

  @override
  StudioDraft call({
    Object? draftId,
    Object? documentJson,
    Object? ruleSnippet,
    Object? valid,
    Object? validationPath = _sentinel,
    Object? lastValidTreeJson = _sentinel,
  }) {
    _value;
    return StudioDraft.fromTrusted(
      draftId: draftId == null ? _value.draftId : draftId as String,
      documentJson: documentJson == null
          ? _value.documentJson
          : documentJson as String,
      ruleSnippet: ruleSnippet == null
          ? _value.ruleSnippet
          : ruleSnippet as String,
      valid: valid == null ? _value.valid : valid as bool,
      validationPath: _zorphyCopyWithIdentical(validationPath, _sentinel)
          ? _value.validationPath
          : validationPath as String?,
      lastValidTreeJson: _zorphyCopyWithIdentical(lastValidTreeJson, _sentinel)
          ? _value.lastValidTreeJson
          : lastValidTreeJson as String?,
    );
  }
}

final class StudioDraftPatch implements ZorphyPatch<StudioDraft> {
  StudioDraftPatch({
    PatchValue<String> draftId = const PatchValue.unchanged(),
    PatchValue<String> documentJson = const PatchValue.unchanged(),
    PatchValue<String> ruleSnippet = const PatchValue.unchanged(),
    PatchValue<bool> valid = const PatchValue.unchanged(),
    PatchValue<String?> validationPath = const PatchValue.unchanged(),
    PatchValue<String?> lastValidTreeJson = const PatchValue.unchanged(),
  }) : draftId = draftId,
       documentJson = documentJson,
       ruleSnippet = ruleSnippet,
       valid = valid,
       validationPath = validationPath,
       lastValidTreeJson = lastValidTreeJson;

  final PatchValue<String> draftId;

  final PatchValue<String> documentJson;

  final PatchValue<String> ruleSnippet;

  final PatchValue<bool> valid;

  final PatchValue<String?> validationPath;

  final PatchValue<String?> lastValidTreeJson;

  StudioDraftPatch withDraftId(String value) {
    return StudioDraftPatch(
      draftId: PatchValue.set(value),
      documentJson: this.documentJson,
      ruleSnippet: this.ruleSnippet,
      valid: this.valid,
      validationPath: this.validationPath,
      lastValidTreeJson: this.lastValidTreeJson,
    );
  }

  StudioDraftPatch withDocumentJson(String value) {
    return StudioDraftPatch(
      draftId: this.draftId,
      documentJson: PatchValue.set(value),
      ruleSnippet: this.ruleSnippet,
      valid: this.valid,
      validationPath: this.validationPath,
      lastValidTreeJson: this.lastValidTreeJson,
    );
  }

  StudioDraftPatch withRuleSnippet(String value) {
    return StudioDraftPatch(
      draftId: this.draftId,
      documentJson: this.documentJson,
      ruleSnippet: PatchValue.set(value),
      valid: this.valid,
      validationPath: this.validationPath,
      lastValidTreeJson: this.lastValidTreeJson,
    );
  }

  StudioDraftPatch withValid(bool value) {
    return StudioDraftPatch(
      draftId: this.draftId,
      documentJson: this.documentJson,
      ruleSnippet: this.ruleSnippet,
      valid: PatchValue.set(value),
      validationPath: this.validationPath,
      lastValidTreeJson: this.lastValidTreeJson,
    );
  }

  StudioDraftPatch withValidationPath(String? value) {
    return StudioDraftPatch(
      draftId: this.draftId,
      documentJson: this.documentJson,
      ruleSnippet: this.ruleSnippet,
      valid: this.valid,
      validationPath: PatchValue.set(value),
      lastValidTreeJson: this.lastValidTreeJson,
    );
  }

  StudioDraftPatch withLastValidTreeJson(String? value) {
    return StudioDraftPatch(
      draftId: this.draftId,
      documentJson: this.documentJson,
      ruleSnippet: this.ruleSnippet,
      valid: this.valid,
      validationPath: this.validationPath,
      lastValidTreeJson: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return draftId.isUnchanged &&
        documentJson.isUnchanged &&
        ruleSnippet.isUnchanged &&
        valid.isUnchanged &&
        validationPath.isUnchanged &&
        lastValidTreeJson.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.draftId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StudioDraft.draftIdPointer
            : '${StudioDraft.draftIdPointer}$pointer',
      );
    }
    for (final pointer in this.documentJson.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StudioDraft.documentJsonPointer
            : '${StudioDraft.documentJsonPointer}$pointer',
      );
    }
    for (final pointer in this.ruleSnippet.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StudioDraft.ruleSnippetPointer
            : '${StudioDraft.ruleSnippetPointer}$pointer',
      );
    }
    for (final pointer in this.valid.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StudioDraft.validPointer
            : '${StudioDraft.validPointer}$pointer',
      );
    }
    for (final pointer in this.validationPath.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StudioDraft.validationPathPointer
            : '${StudioDraft.validationPathPointer}$pointer',
      );
    }
    for (final pointer in this.lastValidTreeJson.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StudioDraft.lastValidTreeJsonPointer
            : '${StudioDraft.lastValidTreeJsonPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  StudioDraft apply(covariant StudioDraft target) {
    if (isEmpty) return target;
    return target.copyWith(
      draftId: this.draftId.isUnchanged
          ? target.draftId
          : this.draftId.valueOrNull,
      documentJson: this.documentJson.isUnchanged
          ? target.documentJson
          : this.documentJson.valueOrNull,
      ruleSnippet: this.ruleSnippet.isUnchanged
          ? target.ruleSnippet
          : this.ruleSnippet.valueOrNull,
      valid: this.valid.isUnchanged ? target.valid : this.valid.valueOrNull,
      validationPath: this.validationPath.isUnchanged
          ? target.validationPath
          : this.validationPath.valueOrNull,
      lastValidTreeJson: this.lastValidTreeJson.isUnchanged
          ? target.lastValidTreeJson
          : this.lastValidTreeJson.valueOrNull,
    );
  }

  @override
  StudioDraftPatch compose(ZorphyPatch<StudioDraft> next) {
    if (next.isEmpty) return this;
    if (next is! StudioDraftPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'StudioDraftPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return StudioDraftPatch(
      draftId: next.draftId.isUnchanged ? this.draftId : next.draftId,
      documentJson: next.documentJson.isUnchanged
          ? this.documentJson
          : next.documentJson,
      ruleSnippet: next.ruleSnippet.isUnchanged
          ? this.ruleSnippet
          : next.ruleSnippet,
      valid: next.valid.isUnchanged ? this.valid : next.valid,
      validationPath: next.validationPath.isUnchanged
          ? this.validationPath
          : next.validationPath,
      lastValidTreeJson: next.lastValidTreeJson.isUnchanged
          ? this.lastValidTreeJson
          : next.lastValidTreeJson,
    );
  }

  @override
  StudioDraftPatch invert(StudioDraft before) {
    return StudioDraftPatch(
      draftId: this.draftId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.draftId),
      documentJson: this.documentJson.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.documentJson),
      ruleSnippet: this.ruleSnippet.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.ruleSnippet),
      valid: this.valid.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.valid),
      validationPath: this.validationPath.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.validationPath),
      lastValidTreeJson: this.lastValidTreeJson.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lastValidTreeJson),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.draftId.isSet) wire['draftId'] = this.draftId.valueOrNull;
    if (this.documentJson.isSet)
      wire['documentJson'] = this.documentJson.valueOrNull;
    if (this.ruleSnippet.isSet)
      wire['ruleSnippet'] = this.ruleSnippet.valueOrNull;
    if (this.valid.isSet) wire['valid'] = this.valid.valueOrNull;
    if (this.validationPath.isSet)
      wire['validationPath'] = this.validationPath.valueOrNull;
    if (this.lastValidTreeJson.isSet)
      wire['lastValidTreeJson'] = this.lastValidTreeJson.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'StudioDraft',
      'patchKind': 'StudioDraft',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static StudioDraftPatch diff(StudioDraft previous, StudioDraft next) {
    if (identical(previous, next)) return StudioDraftPatch();
    final patch_draftId = previous.draftId != next.draftId
        ? PatchValue<String>.set(next.draftId)
        : const PatchValue<String>.unchanged();
    final patch_documentJson = previous.documentJson != next.documentJson
        ? PatchValue<String>.set(next.documentJson)
        : const PatchValue<String>.unchanged();
    final patch_ruleSnippet = previous.ruleSnippet != next.ruleSnippet
        ? PatchValue<String>.set(next.ruleSnippet)
        : const PatchValue<String>.unchanged();
    final patch_valid = previous.valid != next.valid
        ? PatchValue<bool>.set(next.valid)
        : const PatchValue<bool>.unchanged();
    final patch_validationPath = previous.validationPath != next.validationPath
        ? PatchValue<String?>.set(next.validationPath)
        : const PatchValue<String?>.unchanged();
    final patch_lastValidTreeJson =
        previous.lastValidTreeJson != next.lastValidTreeJson
        ? PatchValue<String?>.set(next.lastValidTreeJson)
        : const PatchValue<String?>.unchanged();
    return StudioDraftPatch(
      draftId: patch_draftId,
      documentJson: patch_documentJson,
      ruleSnippet: patch_ruleSnippet,
      valid: patch_valid,
      validationPath: patch_validationPath,
      lastValidTreeJson: patch_lastValidTreeJson,
    );
  }

  static ZorphyBoundaryResult<StudioDraftPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? draftIdValue;
    if (ops != null && ops.containsKey('draftId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['draftId'],
        '$prefix/draftId',
        violations,
      );
      draftIdValue = (() {
        final draftIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/draftId',
          violations,
        );
        return draftIdDecoded == null
            ? null
            : PatchValue<String>.set(draftIdDecoded);
      })();
    }
    PatchValue<String>? documentJsonValue;
    if (ops != null && ops.containsKey('documentJson')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['documentJson'],
        '$prefix/documentJson',
        violations,
      );
      documentJsonValue = (() {
        final documentJsonDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/documentJson',
          violations,
        );
        return documentJsonDecoded == null
            ? null
            : PatchValue<String>.set(documentJsonDecoded);
      })();
    }
    PatchValue<String>? ruleSnippetValue;
    if (ops != null && ops.containsKey('ruleSnippet')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['ruleSnippet'],
        '$prefix/ruleSnippet',
        violations,
      );
      ruleSnippetValue = (() {
        final ruleSnippetDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/ruleSnippet',
          violations,
        );
        return ruleSnippetDecoded == null
            ? null
            : PatchValue<String>.set(ruleSnippetDecoded);
      })();
    }
    PatchValue<bool>? validValue;
    if (ops != null && ops.containsKey('valid')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['valid'],
        '$prefix/valid',
        violations,
      );
      validValue = (() {
        final validDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/valid',
          violations,
        );
        return validDecoded == null ? null : PatchValue<bool>.set(validDecoded);
      })();
    }
    PatchValue<String?>? validationPathValue;
    if (ops != null && ops.containsKey('validationPath')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['validationPath'],
        '$prefix/validationPath',
        violations,
      );
      validationPathValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final validationPathDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/validationPath',
          violations,
        );
        return validationPathDecoded == null
            ? null
            : PatchValue<String?>.set(validationPathDecoded);
      })();
    }
    PatchValue<String?>? lastValidTreeJsonValue;
    if (ops != null && ops.containsKey('lastValidTreeJson')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lastValidTreeJson'],
        '$prefix/lastValidTreeJson',
        violations,
      );
      lastValidTreeJsonValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final lastValidTreeJsonDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/lastValidTreeJson',
          violations,
        );
        return lastValidTreeJsonDecoded == null
            ? null
            : PatchValue<String?>.set(lastValidTreeJsonDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<StudioDraftPatch>(
        targetType: 'StudioDraftPatch',
        violations: violations,
      );
    }
    return BoundaryOk<StudioDraftPatch>(
      StudioDraftPatch(
        draftId: draftIdValue ?? const PatchValue<String>.unchanged(),
        documentJson: documentJsonValue ?? const PatchValue<String>.unchanged(),
        ruleSnippet: ruleSnippetValue ?? const PatchValue<String>.unchanged(),
        valid: validValue ?? const PatchValue<bool>.unchanged(),
        validationPath:
            validationPathValue ?? const PatchValue<String?>.unchanged(),
        lastValidTreeJson:
            lastValidTreeJsonValue ?? const PatchValue<String?>.unchanged(),
      ),
    );
  }
}

class StudioDraftMockData {
  StudioDraftMockData._();

  static StudioDraft single({int seed = 0, int depth = 0}) {
    return StudioDraft.fromTrusted(
      draftId: 'draftid-${seed}',
      documentJson: 'documentjson-${seed}',
      ruleSnippet: 'rulesnippet-${seed}',
      valid: seed.isEven,
      validationPath: 'validationpath-${seed}',
      lastValidTreeJson: 'lastvalidtreejson-${seed}',
    );
  }

  static StudioDraft? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StudioDraft> list({int count = 10}) {
    return List<StudioDraft>.generate(count, (index) => single(seed: index));
  }

  static StudioDraftPatch samplePatch() {
    var patch = StudioDraftPatch();
    patch = patch.withDraftId('draftid-${0}');
    patch = patch.withDocumentJson('documentjson-${0}');
    patch = patch.withRuleSnippet('rulesnippet-${0}');
    patch = patch.withValid(0.isEven);
    patch = patch.withValidationPath('validationpath-${0}');
    patch = patch.withLastValidTreeJson('lastvalidtreejson-${0}');
    return patch;
  }
}

class StudioDraftWireFixtures {
  StudioDraftWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StudioDraftMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('draftId'));
    maps.add(Map<String, Object?>.of(base)..['draftId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('documentJson'));
    maps.add(Map<String, Object?>.of(base)..['documentJson'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('ruleSnippet'));
    maps.add(Map<String, Object?>.of(base)..['ruleSnippet'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('valid'));
    maps.add(Map<String, Object?>.of(base)..['valid'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['validationPath'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['lastValidTreeJson'] = 12345);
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

/// Typed lenses over [StudioDraft] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StudioDraft.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StudioDraftLenses {
  const StudioDraftLenses();

  ZorphyLens<StudioDraft, String> get draftId =>
      const ZorphyLens<StudioDraft, String>(
        path: StudioDraft.draftIdPointer,
        get: _getDraftId,
        set: _setDraftId,
      );

  static String _getDraftId(StudioDraft root) => root.draftId;

  static StudioDraft _setDraftId(StudioDraft root, String value) =>
      root.copyWith(draftId: value);

  ZorphyLens<StudioDraft, String> get documentJson =>
      const ZorphyLens<StudioDraft, String>(
        path: StudioDraft.documentJsonPointer,
        get: _getDocumentJson,
        set: _setDocumentJson,
      );

  static String _getDocumentJson(StudioDraft root) => root.documentJson;

  static StudioDraft _setDocumentJson(StudioDraft root, String value) =>
      root.copyWith(documentJson: value);

  ZorphyLens<StudioDraft, String> get ruleSnippet =>
      const ZorphyLens<StudioDraft, String>(
        path: StudioDraft.ruleSnippetPointer,
        get: _getRuleSnippet,
        set: _setRuleSnippet,
      );

  static String _getRuleSnippet(StudioDraft root) => root.ruleSnippet;

  static StudioDraft _setRuleSnippet(StudioDraft root, String value) =>
      root.copyWith(ruleSnippet: value);

  ZorphyLens<StudioDraft, bool> get valid =>
      const ZorphyLens<StudioDraft, bool>(
        path: StudioDraft.validPointer,
        get: _getValid,
        set: _setValid,
      );

  static bool _getValid(StudioDraft root) => root.valid;

  static StudioDraft _setValid(StudioDraft root, bool value) =>
      root.copyWith(valid: value);

  ZorphyLens<StudioDraft, String?> get validationPath =>
      const ZorphyLens<StudioDraft, String?>(
        path: StudioDraft.validationPathPointer,
        get: _getValidationPath,
        set: _setValidationPath,
      );

  static String? _getValidationPath(StudioDraft root) => root.validationPath;

  static StudioDraft _setValidationPath(StudioDraft root, String? value) =>
      root.copyWith(validationPath: value);

  ZorphyLens<StudioDraft, String?> get lastValidTreeJson =>
      const ZorphyLens<StudioDraft, String?>(
        path: StudioDraft.lastValidTreeJsonPointer,
        get: _getLastValidTreeJson,
        set: _setLastValidTreeJson,
      );

  static String? _getLastValidTreeJson(StudioDraft root) =>
      root.lastValidTreeJson;

  static StudioDraft _setLastValidTreeJson(StudioDraft root, String? value) =>
      root.copyWith(lastValidTreeJson: value);
}

/// Typed field descriptors over [StudioDraft] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StudioDraftFields.all`.
abstract final class StudioDraftFields {
  static const ZorphyField<StudioDraft, String> draftId =
      ZorphyField<StudioDraft, String>(
        name: 'draftId',
        jsonKey: 'draftId',
        pointer: StudioDraft.draftIdPointer,
        get: _getDraftId,
        set: _setDraftId,
      );

  static const ZorphyField<StudioDraft, String> documentJson =
      ZorphyField<StudioDraft, String>(
        name: 'documentJson',
        jsonKey: 'documentJson',
        pointer: StudioDraft.documentJsonPointer,
        get: _getDocumentJson,
        set: _setDocumentJson,
      );

  static const ZorphyField<StudioDraft, String> ruleSnippet =
      ZorphyField<StudioDraft, String>(
        name: 'ruleSnippet',
        jsonKey: 'ruleSnippet',
        pointer: StudioDraft.ruleSnippetPointer,
        get: _getRuleSnippet,
        set: _setRuleSnippet,
      );

  static const ZorphyField<StudioDraft, bool> valid =
      ZorphyField<StudioDraft, bool>(
        name: 'valid',
        jsonKey: 'valid',
        pointer: StudioDraft.validPointer,
        get: _getValid,
        set: _setValid,
      );

  static const ZorphyField<StudioDraft, String?> validationPath =
      ZorphyField<StudioDraft, String?>(
        name: 'validationPath',
        jsonKey: 'validationPath',
        pointer: StudioDraft.validationPathPointer,
        get: _getValidationPath,
        set: _setValidationPath,
      );

  static const ZorphyField<StudioDraft, String?> lastValidTreeJson =
      ZorphyField<StudioDraft, String?>(
        name: 'lastValidTreeJson',
        jsonKey: 'lastValidTreeJson',
        pointer: StudioDraft.lastValidTreeJsonPointer,
        get: _getLastValidTreeJson,
        set: _setLastValidTreeJson,
      );

  static final List<ZorphyField<StudioDraft, Object?>> all = List.unmodifiable([
    draftId.asObject,
    documentJson.asObject,
    ruleSnippet.asObject,
    valid.asObject,
    validationPath.asObject,
    lastValidTreeJson.asObject,
  ]);

  static String _getDraftId(StudioDraft root) => root.draftId;

  static StudioDraft _setDraftId(StudioDraft root, String value) =>
      root.copyWith(draftId: value);

  static String _getDocumentJson(StudioDraft root) => root.documentJson;

  static StudioDraft _setDocumentJson(StudioDraft root, String value) =>
      root.copyWith(documentJson: value);

  static String _getRuleSnippet(StudioDraft root) => root.ruleSnippet;

  static StudioDraft _setRuleSnippet(StudioDraft root, String value) =>
      root.copyWith(ruleSnippet: value);

  static bool _getValid(StudioDraft root) => root.valid;

  static StudioDraft _setValid(StudioDraft root, bool value) =>
      root.copyWith(valid: value);

  static String? _getValidationPath(StudioDraft root) => root.validationPath;

  static StudioDraft _setValidationPath(StudioDraft root, String? value) =>
      root.copyWith(validationPath: value);

  static String? _getLastValidTreeJson(StudioDraft root) =>
      root.lastValidTreeJson;

  static StudioDraft _setLastValidTreeJson(StudioDraft root, String? value) =>
      root.copyWith(lastValidTreeJson: value);
}

/// The reflection-free descriptor for [StudioDraft] (issue #251).
final class _StudioDraftDescriptor
    implements
        ZorphySingleKeyDescriptor<StudioDraft>,
        ZorphyPatchWireDecodable<StudioDraft>,
        ZorphyKeyMapDigestible<StudioDraft>,
        ZorphySingleKeyDigestible<StudioDraft> {
  const _StudioDraftDescriptor._();

  String get typeName {
    return 'StudioDraft';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<StudioDraft, Object?>> get principalKeyFields {
    return [
      Field<StudioDraft, Object?>(
        'draftId',
        (entity) => entity.draftId,
        (entity, value) => entity.copyWith(draftId: value as String),
      ),
    ];
  }

  Field<StudioDraft, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(StudioDraft entity) {
    return <String, Object?>{'draftId': entity.draftId};
  }

  ZorphyBoundaryResult<void> validateKey(StudioDraft entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'StudioDraft',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(StudioDraft entity) {
    return _keySegment('draftId', entity.draftId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'draftId', 'expected String');
    }
    return _keySegment('draftId', key);
  }

  Object? keyComponent(StudioDraft entity, String field) {
    switch (field) {
      case 'draftId':
        return entity.draftId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['draftId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: StudioDraft.draftIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'StudioDraft',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<StudioDraft, Object?>> get fields {
    return [
      Field<StudioDraft, Object?>(
        'draftId',
        (entity) => entity.draftId,
        (entity, value) => entity.copyWith(draftId: value as String),
      ),
      Field<StudioDraft, Object?>(
        'documentJson',
        (entity) => entity.documentJson,
        (entity, value) => entity.copyWith(documentJson: value as String),
      ),
      Field<StudioDraft, Object?>(
        'ruleSnippet',
        (entity) => entity.ruleSnippet,
        (entity, value) => entity.copyWith(ruleSnippet: value as String),
      ),
      Field<StudioDraft, Object?>(
        'valid',
        (entity) => entity.valid,
        (entity, value) => entity.copyWith(valid: value as bool),
      ),
      Field<StudioDraft, Object?>(
        'validationPath',
        (entity) => entity.validationPath,
        (entity, value) => entity.copyWith(validationPath: value as String?),
      ),
      Field<StudioDraft, Object?>(
        'lastValidTreeJson',
        (entity) => entity.lastValidTreeJson,
        (entity, value) => entity.copyWith(lastValidTreeJson: value as String?),
      ),
    ];
  }

  List<ZorphyIndex<StudioDraft>> get indexes {
    return const <ZorphyIndex<StudioDraft>>[];
  }

  ZorphyPatch<StudioDraft> diff(StudioDraft previous, StudioDraft next) {
    return StudioDraftPatch.diff(previous, next);
  }

  StudioDraft applyPatch(StudioDraft entity, ZorphyPatch<StudioDraft> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(StudioDraft entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StudioDraft> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StudioDraft.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<StudioDraft>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return StudioDraftPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<StudioDraft>>>(
          (value) => BoundaryOk<ZorphyPatch<StudioDraft>>(value),
          (error) => BoundaryErr<ZorphyPatch<StudioDraft>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('draftId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(StudioDraft entity) {
    return entity.draftId;
  }

  Field<StudioDraft, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<StudioDraft> a,
    ZorphyPatch<StudioDraft> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<StudioDraft> composePatches(
    ZorphyPatch<StudioDraft> base,
    ZorphyPatch<StudioDraft> next,
  ) {
    return base.compose(next);
  }
}
