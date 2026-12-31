// dart format width=80
part of 'diagnostic_export.dart';

// ignore_for_file: type=lint
final class DiagnosticExport
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  DiagnosticExport.fromTrusted({
    required this.exportId,
    required this.createdAt,
    required this.spanCount,
    required List<String> redactedFields,
    required List<String> preservedFields,
    required this.bundleJson,
  }) : redactedFields = List<String>.unmodifiable(redactedFields),
       preservedFields = List<String>.unmodifiable(preservedFields);

  final String exportId;

  final DateTime createdAt;

  final int spanCount;

  final List<String> redactedFields;

  final List<String> preservedFields;

  final String bundleJson;

  static const DiagnosticExportLenses lenses = DiagnosticExportLenses();

  static const ZorphySingleKeyDescriptor<DiagnosticExport> descriptor =
      _DiagnosticExportDescriptor._();

  static const String exportIdPointer = '/exportId';

  static const String createdAtPointer = '/createdAt';

  static const String spanCountPointer = '/spanCount';

  static const String redactedFieldsPointer = '/redactedFields';

  static const String preservedFieldsPointer = '/preservedFields';

  static const String bundleJsonPointer = '/bundleJson';

  DiagnosticExportCopyWith get copyWith => _DiagnosticExportCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiagnosticExport &&
        this.exportId == other.exportId &&
        this.createdAt == other.createdAt &&
        this.spanCount == other.spanCount &&
        ZorphyCollections.equals(this.redactedFields, other.redactedFields) &&
        ZorphyCollections.equals(this.preservedFields, other.preservedFields) &&
        this.bundleJson == other.bundleJson;
  }

  @override
  int get hashCode => Object.hashAll([
    exportId,
    createdAt,
    spanCount,
    ZorphyCollections.hash(redactedFields),
    ZorphyCollections.hash(preservedFields),
    bundleJson,
  ]);

  @override
  String toString() =>
      'DiagnosticExport(exportId: ${exportId}, createdAt: ${createdAt}, spanCount: ${spanCount}, redactedFields: ${redactedFields}, preservedFields: ${preservedFields}, bundleJson: ${bundleJson})';

  String get principalKey => exportId;

  static ZorphyBoundaryResult<DiagnosticExport> fromWire(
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
      return BoundaryErr<DiagnosticExport>(
        targetType: 'DiagnosticExport',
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
          'exportId',
          'createdAt',
          'spanCount',
          'redactedFields',
          'preservedFields',
          'bundleJson',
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
    final Object? raw_exportId = rawMap['exportId'];
    final String? _exportId = _boundaryAs<String>(
      raw_exportId,
      exportIdPointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_spanCount = rawMap['spanCount'];
    final int? _spanCount = _boundaryAs<int>(
      raw_spanCount,
      spanCountPointer,
      violations,
    );
    final Object? raw_redactedFields = rawMap['redactedFields'];
    List<String>? _redactedFields;
    final list_redactedFields = _boundaryList(
      raw_redactedFields,
      redactedFieldsPointer,
      violations,
    );
    if (list_redactedFields != null) {
      final decoded_redactedFields = <String>[];
      for (var i = 0; i < list_redactedFields.length; i++) {
        final path_redactedFields = redactedFieldsPointer + '[$i]';
        final element_redactedFields = _boundaryAs<String>(
          list_redactedFields[i],
          path_redactedFields,
          violations,
        );
        if (element_redactedFields != null) {
          decoded_redactedFields.add(element_redactedFields);
        }
      }
      _redactedFields = decoded_redactedFields;
    }
    final Object? raw_preservedFields = rawMap['preservedFields'];
    List<String>? _preservedFields;
    final list_preservedFields = _boundaryList(
      raw_preservedFields,
      preservedFieldsPointer,
      violations,
    );
    if (list_preservedFields != null) {
      final decoded_preservedFields = <String>[];
      for (var i = 0; i < list_preservedFields.length; i++) {
        final path_preservedFields = preservedFieldsPointer + '[$i]';
        final element_preservedFields = _boundaryAs<String>(
          list_preservedFields[i],
          path_preservedFields,
          violations,
        );
        if (element_preservedFields != null) {
          decoded_preservedFields.add(element_preservedFields);
        }
      }
      _preservedFields = decoded_preservedFields;
    }
    final Object? raw_bundleJson = rawMap['bundleJson'];
    final String? _bundleJson = _boundaryAs<String>(
      raw_bundleJson,
      bundleJsonPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<DiagnosticExport>(
        targetType: 'DiagnosticExport',
        violations: violations,
      );
    }
    return BoundaryOk<DiagnosticExport>(
      DiagnosticExport.fromTrusted(
        exportId: _exportId!,
        createdAt: _createdAt!,
        spanCount: _spanCount!,
        redactedFields: _redactedFields!,
        preservedFields: _preservedFields!,
        bundleJson: _bundleJson!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DiagnosticExport',
      );
    }
    final map = <String, Object?>{};
    map['exportId'] = this.exportId;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['spanCount'] = this.spanCount;
    map['redactedFields'] = this.redactedFields;
    map['preservedFields'] = this.preservedFields;
    map['bundleJson'] = this.bundleJson;
    return map;
  }

  static ZorphyBoundaryResult<DiagnosticExport> fromJson(
    Map<String, dynamic> json,
  ) {
    return DiagnosticExport.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DiagnosticExport].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DiagnosticExport, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      exportIdPointer => ZorphyLens<DiagnosticExport, Object?>(
        path: exportIdPointer,
        get: (root) => root.exportId,
        set: (root, value) => root.copyWith(exportId: value as String),
      ),
      createdAtPointer => ZorphyLens<DiagnosticExport, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      spanCountPointer => ZorphyLens<DiagnosticExport, Object?>(
        path: spanCountPointer,
        get: (root) => root.spanCount,
        set: (root, value) => root.copyWith(spanCount: value as int),
      ),
      redactedFieldsPointer => ZorphyLens<DiagnosticExport, Object?>(
        path: redactedFieldsPointer,
        get: (root) => root.redactedFields,
        set: (root, value) =>
            root.copyWith(redactedFields: value as List<String>),
      ),
      preservedFieldsPointer => ZorphyLens<DiagnosticExport, Object?>(
        path: preservedFieldsPointer,
        get: (root) => root.preservedFields,
        set: (root, value) =>
            root.copyWith(preservedFields: value as List<String>),
      ),
      bundleJsonPointer => ZorphyLens<DiagnosticExport, Object?>(
        path: bundleJsonPointer,
        get: (root) => root.bundleJson,
        set: (root, value) => root.copyWith(bundleJson: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class DiagnosticExportCopyWith {
  DiagnosticExport call({
    String? exportId,
    DateTime? createdAt,
    int? spanCount,
    List<String>? redactedFields,
    List<String>? preservedFields,
    String? bundleJson,
  });
}

final class _DiagnosticExportCopyWith implements DiagnosticExportCopyWith {
  const _DiagnosticExportCopyWith(this._value);

  final DiagnosticExport _value;

  @override
  DiagnosticExport call({
    Object? exportId,
    Object? createdAt,
    Object? spanCount,
    Object? redactedFields,
    Object? preservedFields,
    Object? bundleJson,
  }) {
    _value;
    return DiagnosticExport.fromTrusted(
      exportId: exportId == null ? _value.exportId : exportId as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      spanCount: spanCount == null ? _value.spanCount : spanCount as int,
      redactedFields: redactedFields == null
          ? _value.redactedFields
          : redactedFields as List<String>,
      preservedFields: preservedFields == null
          ? _value.preservedFields
          : preservedFields as List<String>,
      bundleJson: bundleJson == null ? _value.bundleJson : bundleJson as String,
    );
  }
}

final class DiagnosticExportPatch implements ZorphyPatch<DiagnosticExport> {
  DiagnosticExportPatch({
    PatchValue<String> exportId = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<int> spanCount = const PatchValue.unchanged(),
    PatchValue<List<String>> redactedFields = const PatchValue.unchanged(),
    PatchValue<List<String>> preservedFields = const PatchValue.unchanged(),
    PatchValue<String> bundleJson = const PatchValue.unchanged(),
  }) : exportId = exportId,
       createdAt = createdAt,
       spanCount = spanCount,
       redactedFields = redactedFields,
       preservedFields = preservedFields,
       bundleJson = bundleJson;

  final PatchValue<String> exportId;

  final PatchValue<DateTime> createdAt;

  final PatchValue<int> spanCount;

  final PatchValue<List<String>> redactedFields;

  final PatchValue<List<String>> preservedFields;

  final PatchValue<String> bundleJson;

  DiagnosticExportPatch withExportId(String value) {
    return DiagnosticExportPatch(
      exportId: PatchValue.set(value),
      createdAt: this.createdAt,
      spanCount: this.spanCount,
      redactedFields: this.redactedFields,
      preservedFields: this.preservedFields,
      bundleJson: this.bundleJson,
    );
  }

  DiagnosticExportPatch withCreatedAt(DateTime value) {
    return DiagnosticExportPatch(
      exportId: this.exportId,
      createdAt: PatchValue.set(value),
      spanCount: this.spanCount,
      redactedFields: this.redactedFields,
      preservedFields: this.preservedFields,
      bundleJson: this.bundleJson,
    );
  }

  DiagnosticExportPatch withSpanCount(int value) {
    return DiagnosticExportPatch(
      exportId: this.exportId,
      createdAt: this.createdAt,
      spanCount: PatchValue.set(value),
      redactedFields: this.redactedFields,
      preservedFields: this.preservedFields,
      bundleJson: this.bundleJson,
    );
  }

  DiagnosticExportPatch withRedactedFields(List<String> value) {
    return DiagnosticExportPatch(
      exportId: this.exportId,
      createdAt: this.createdAt,
      spanCount: this.spanCount,
      redactedFields: PatchValue.set(value),
      preservedFields: this.preservedFields,
      bundleJson: this.bundleJson,
    );
  }

  DiagnosticExportPatch withPreservedFields(List<String> value) {
    return DiagnosticExportPatch(
      exportId: this.exportId,
      createdAt: this.createdAt,
      spanCount: this.spanCount,
      redactedFields: this.redactedFields,
      preservedFields: PatchValue.set(value),
      bundleJson: this.bundleJson,
    );
  }

  DiagnosticExportPatch withBundleJson(String value) {
    return DiagnosticExportPatch(
      exportId: this.exportId,
      createdAt: this.createdAt,
      spanCount: this.spanCount,
      redactedFields: this.redactedFields,
      preservedFields: this.preservedFields,
      bundleJson: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return exportId.isUnchanged &&
        createdAt.isUnchanged &&
        spanCount.isUnchanged &&
        redactedFields.isUnchanged &&
        preservedFields.isUnchanged &&
        bundleJson.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.exportId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DiagnosticExport.exportIdPointer
            : '${DiagnosticExport.exportIdPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DiagnosticExport.createdAtPointer
            : '${DiagnosticExport.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.spanCount.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DiagnosticExport.spanCountPointer
            : '${DiagnosticExport.spanCountPointer}$pointer',
      );
    }
    for (final pointer in this.redactedFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DiagnosticExport.redactedFieldsPointer
            : '${DiagnosticExport.redactedFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.preservedFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DiagnosticExport.preservedFieldsPointer
            : '${DiagnosticExport.preservedFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.bundleJson.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DiagnosticExport.bundleJsonPointer
            : '${DiagnosticExport.bundleJsonPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  DiagnosticExport apply(covariant DiagnosticExport target) {
    if (isEmpty) return target;
    return target.copyWith(
      exportId: this.exportId.isUnchanged
          ? target.exportId
          : this.exportId.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      spanCount: this.spanCount.isUnchanged
          ? target.spanCount
          : this.spanCount.valueOrNull,
      redactedFields: this.redactedFields.isUnchanged
          ? target.redactedFields
          : this.redactedFields.valueOrNull,
      preservedFields: this.preservedFields.isUnchanged
          ? target.preservedFields
          : this.preservedFields.valueOrNull,
      bundleJson: this.bundleJson.isUnchanged
          ? target.bundleJson
          : this.bundleJson.valueOrNull,
    );
  }

  @override
  DiagnosticExportPatch compose(ZorphyPatch<DiagnosticExport> next) {
    if (next.isEmpty) return this;
    if (next is! DiagnosticExportPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'DiagnosticExportPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return DiagnosticExportPatch(
      exportId: next.exportId.isUnchanged ? this.exportId : next.exportId,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      spanCount: next.spanCount.isUnchanged ? this.spanCount : next.spanCount,
      redactedFields: next.redactedFields.isUnchanged
          ? this.redactedFields
          : next.redactedFields,
      preservedFields: next.preservedFields.isUnchanged
          ? this.preservedFields
          : next.preservedFields,
      bundleJson: next.bundleJson.isUnchanged
          ? this.bundleJson
          : next.bundleJson,
    );
  }

  @override
  DiagnosticExportPatch invert(DiagnosticExport before) {
    return DiagnosticExportPatch(
      exportId: this.exportId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.exportId),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      spanCount: this.spanCount.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.spanCount),
      redactedFields: this.redactedFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.redactedFields),
      preservedFields: this.preservedFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.preservedFields),
      bundleJson: this.bundleJson.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.bundleJson),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.exportId.isSet) wire['exportId'] = this.exportId.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.spanCount.isSet) wire['spanCount'] = this.spanCount.valueOrNull;
    if (this.redactedFields.isSet)
      wire['redactedFields'] = this.redactedFields.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.preservedFields.isSet)
      wire['preservedFields'] = this.preservedFields.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.bundleJson.isSet) wire['bundleJson'] = this.bundleJson.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'DiagnosticExport',
      'patchKind': 'DiagnosticExport',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static DiagnosticExportPatch diff(
    DiagnosticExport previous,
    DiagnosticExport next,
  ) {
    if (identical(previous, next)) return DiagnosticExportPatch();
    final patch_exportId = previous.exportId != next.exportId
        ? PatchValue<String>.set(next.exportId)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_spanCount = previous.spanCount != next.spanCount
        ? PatchValue<int>.set(next.spanCount)
        : const PatchValue<int>.unchanged();
    final patch_redactedFields =
        !zorphyCollectionEquals(previous.redactedFields, next.redactedFields)
        ? PatchValue<List<String>>.set(next.redactedFields)
        : const PatchValue<List<String>>.unchanged();
    final patch_preservedFields =
        !zorphyCollectionEquals(previous.preservedFields, next.preservedFields)
        ? PatchValue<List<String>>.set(next.preservedFields)
        : const PatchValue<List<String>>.unchanged();
    final patch_bundleJson = previous.bundleJson != next.bundleJson
        ? PatchValue<String>.set(next.bundleJson)
        : const PatchValue<String>.unchanged();
    return DiagnosticExportPatch(
      exportId: patch_exportId,
      createdAt: patch_createdAt,
      spanCount: patch_spanCount,
      redactedFields: patch_redactedFields,
      preservedFields: patch_preservedFields,
      bundleJson: patch_bundleJson,
    );
  }

  static ZorphyBoundaryResult<DiagnosticExportPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? exportIdValue;
    if (ops != null && ops.containsKey('exportId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['exportId'],
        '$prefix/exportId',
        violations,
      );
      exportIdValue = (() {
        final exportIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/exportId',
          violations,
        );
        return exportIdDecoded == null
            ? null
            : PatchValue<String>.set(exportIdDecoded);
      })();
    }
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<int>? spanCountValue;
    if (ops != null && ops.containsKey('spanCount')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['spanCount'],
        '$prefix/spanCount',
        violations,
      );
      spanCountValue = (() {
        final spanCountDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/spanCount',
          violations,
        );
        return spanCountDecoded == null
            ? null
            : PatchValue<int>.set(spanCountDecoded);
      })();
    }
    PatchValue<List<String>>? redactedFieldsValue;
    if (ops != null && ops.containsKey('redactedFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['redactedFields'],
        '$prefix/redactedFields',
        violations,
      );
      redactedFieldsValue = (() {
        final redactedFieldsDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/redactedFields',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return redactedFieldsDecoded == null
            ? null
            : PatchValue<List<String>>.set(redactedFieldsDecoded);
      })();
    }
    PatchValue<List<String>>? preservedFieldsValue;
    if (ops != null && ops.containsKey('preservedFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['preservedFields'],
        '$prefix/preservedFields',
        violations,
      );
      preservedFieldsValue = (() {
        final preservedFieldsDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/preservedFields',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return preservedFieldsDecoded == null
            ? null
            : PatchValue<List<String>>.set(preservedFieldsDecoded);
      })();
    }
    PatchValue<String>? bundleJsonValue;
    if (ops != null && ops.containsKey('bundleJson')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['bundleJson'],
        '$prefix/bundleJson',
        violations,
      );
      bundleJsonValue = (() {
        final bundleJsonDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/bundleJson',
          violations,
        );
        return bundleJsonDecoded == null
            ? null
            : PatchValue<String>.set(bundleJsonDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DiagnosticExportPatch>(
        targetType: 'DiagnosticExportPatch',
        violations: violations,
      );
    }
    return BoundaryOk<DiagnosticExportPatch>(
      DiagnosticExportPatch(
        exportId: exportIdValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        spanCount: spanCountValue ?? const PatchValue<int>.unchanged(),
        redactedFields:
            redactedFieldsValue ?? const PatchValue<List<String>>.unchanged(),
        preservedFields:
            preservedFieldsValue ?? const PatchValue<List<String>>.unchanged(),
        bundleJson: bundleJsonValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class DiagnosticExportMockData {
  DiagnosticExportMockData._();

  static DiagnosticExport single({int seed = 0, int depth = 0}) {
    return DiagnosticExport.fromTrusted(
      exportId: 'exportid-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      spanCount: seed % 97 + 485,
      redactedFields: ['redactedfields-${seed}'],
      preservedFields: ['preservedfields-${seed}'],
      bundleJson: 'bundlejson-${seed}',
    );
  }

  static DiagnosticExport? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DiagnosticExport> list({int count = 10}) {
    return List<DiagnosticExport>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static DiagnosticExportPatch samplePatch() {
    var patch = DiagnosticExportPatch();
    patch = patch.withExportId('exportid-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withSpanCount(0 % 97 + 485);
    patch = patch.withRedactedFields(['redactedfields-${0}']);
    patch = patch.withPreservedFields(['preservedfields-${0}']);
    patch = patch.withBundleJson('bundlejson-${0}');
    return patch;
  }
}

class DiagnosticExportWireFixtures {
  DiagnosticExportWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DiagnosticExportMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('exportId'));
    maps.add(Map<String, Object?>.of(base)..['exportId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('spanCount'));
    maps.add(Map<String, Object?>.of(base)..['spanCount'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('redactedFields'));
    maps.add(Map<String, Object?>.of(base)..['redactedFields'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('preservedFields'));
    maps.add(Map<String, Object?>.of(base)..['preservedFields'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('bundleJson'));
    maps.add(Map<String, Object?>.of(base)..['bundleJson'] = 12345);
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [DiagnosticExport] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DiagnosticExport.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DiagnosticExportLenses {
  const DiagnosticExportLenses();

  ZorphyLens<DiagnosticExport, String> get exportId =>
      const ZorphyLens<DiagnosticExport, String>(
        path: DiagnosticExport.exportIdPointer,
        get: _getExportId,
        set: _setExportId,
      );

  static String _getExportId(DiagnosticExport root) => root.exportId;

  static DiagnosticExport _setExportId(DiagnosticExport root, String value) =>
      root.copyWith(exportId: value);

  ZorphyLens<DiagnosticExport, DateTime> get createdAt =>
      const ZorphyLens<DiagnosticExport, DateTime>(
        path: DiagnosticExport.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(DiagnosticExport root) => root.createdAt;

  static DiagnosticExport _setCreatedAt(
    DiagnosticExport root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<DiagnosticExport, int> get spanCount =>
      const ZorphyLens<DiagnosticExport, int>(
        path: DiagnosticExport.spanCountPointer,
        get: _getSpanCount,
        set: _setSpanCount,
      );

  static int _getSpanCount(DiagnosticExport root) => root.spanCount;

  static DiagnosticExport _setSpanCount(DiagnosticExport root, int value) =>
      root.copyWith(spanCount: value);

  ZorphyLens<DiagnosticExport, List<String>> get redactedFields =>
      const ZorphyLens<DiagnosticExport, List<String>>(
        path: DiagnosticExport.redactedFieldsPointer,
        get: _getRedactedFields,
        set: _setRedactedFields,
      );

  static List<String> _getRedactedFields(DiagnosticExport root) =>
      root.redactedFields;

  static DiagnosticExport _setRedactedFields(
    DiagnosticExport root,
    List<String> value,
  ) => root.copyWith(redactedFields: value);

  ZorphyLens<DiagnosticExport, List<String>> get preservedFields =>
      const ZorphyLens<DiagnosticExport, List<String>>(
        path: DiagnosticExport.preservedFieldsPointer,
        get: _getPreservedFields,
        set: _setPreservedFields,
      );

  static List<String> _getPreservedFields(DiagnosticExport root) =>
      root.preservedFields;

  static DiagnosticExport _setPreservedFields(
    DiagnosticExport root,
    List<String> value,
  ) => root.copyWith(preservedFields: value);

  ZorphyLens<DiagnosticExport, String> get bundleJson =>
      const ZorphyLens<DiagnosticExport, String>(
        path: DiagnosticExport.bundleJsonPointer,
        get: _getBundleJson,
        set: _setBundleJson,
      );

  static String _getBundleJson(DiagnosticExport root) => root.bundleJson;

  static DiagnosticExport _setBundleJson(DiagnosticExport root, String value) =>
      root.copyWith(bundleJson: value);
}

/// Typed field descriptors over [DiagnosticExport] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DiagnosticExportFields.all`.
abstract final class DiagnosticExportFields {
  static const ZorphyField<DiagnosticExport, String> exportId =
      ZorphyField<DiagnosticExport, String>(
        name: 'exportId',
        jsonKey: 'exportId',
        pointer: DiagnosticExport.exportIdPointer,
        get: _getExportId,
        set: _setExportId,
      );

  static const ZorphyField<DiagnosticExport, DateTime> createdAt =
      ZorphyField<DiagnosticExport, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: DiagnosticExport.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<DiagnosticExport, int> spanCount =
      ZorphyField<DiagnosticExport, int>(
        name: 'spanCount',
        jsonKey: 'spanCount',
        pointer: DiagnosticExport.spanCountPointer,
        get: _getSpanCount,
        set: _setSpanCount,
      );

  static const ZorphyField<DiagnosticExport, List<String>> redactedFields =
      ZorphyField<DiagnosticExport, List<String>>(
        name: 'redactedFields',
        jsonKey: 'redactedFields',
        pointer: DiagnosticExport.redactedFieldsPointer,
        get: _getRedactedFields,
        set: _setRedactedFields,
      );

  static const ZorphyField<DiagnosticExport, List<String>> preservedFields =
      ZorphyField<DiagnosticExport, List<String>>(
        name: 'preservedFields',
        jsonKey: 'preservedFields',
        pointer: DiagnosticExport.preservedFieldsPointer,
        get: _getPreservedFields,
        set: _setPreservedFields,
      );

  static const ZorphyField<DiagnosticExport, String> bundleJson =
      ZorphyField<DiagnosticExport, String>(
        name: 'bundleJson',
        jsonKey: 'bundleJson',
        pointer: DiagnosticExport.bundleJsonPointer,
        get: _getBundleJson,
        set: _setBundleJson,
      );

  static final List<ZorphyField<DiagnosticExport, Object?>> all =
      List.unmodifiable([
        exportId.asObject,
        createdAt.asObject,
        spanCount.asObject,
        redactedFields.asObject,
        preservedFields.asObject,
        bundleJson.asObject,
      ]);

  static String _getExportId(DiagnosticExport root) => root.exportId;

  static DiagnosticExport _setExportId(DiagnosticExport root, String value) =>
      root.copyWith(exportId: value);

  static DateTime _getCreatedAt(DiagnosticExport root) => root.createdAt;

  static DiagnosticExport _setCreatedAt(
    DiagnosticExport root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static int _getSpanCount(DiagnosticExport root) => root.spanCount;

  static DiagnosticExport _setSpanCount(DiagnosticExport root, int value) =>
      root.copyWith(spanCount: value);

  static List<String> _getRedactedFields(DiagnosticExport root) =>
      root.redactedFields;

  static DiagnosticExport _setRedactedFields(
    DiagnosticExport root,
    List<String> value,
  ) => root.copyWith(redactedFields: value);

  static List<String> _getPreservedFields(DiagnosticExport root) =>
      root.preservedFields;

  static DiagnosticExport _setPreservedFields(
    DiagnosticExport root,
    List<String> value,
  ) => root.copyWith(preservedFields: value);

  static String _getBundleJson(DiagnosticExport root) => root.bundleJson;

  static DiagnosticExport _setBundleJson(DiagnosticExport root, String value) =>
      root.copyWith(bundleJson: value);
}

/// The reflection-free descriptor for [DiagnosticExport] (issue #251).
final class _DiagnosticExportDescriptor
    implements
        ZorphySingleKeyDescriptor<DiagnosticExport>,
        ZorphyPatchWireDecodable<DiagnosticExport>,
        ZorphyKeyMapDigestible<DiagnosticExport>,
        ZorphySingleKeyDigestible<DiagnosticExport> {
  const _DiagnosticExportDescriptor._();

  String get typeName {
    return 'DiagnosticExport';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<DiagnosticExport, Object?>> get principalKeyFields {
    return [
      Field<DiagnosticExport, Object?>(
        'exportId',
        (entity) => entity.exportId,
        (entity, value) => entity.copyWith(exportId: value as String),
      ),
    ];
  }

  Field<DiagnosticExport, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(DiagnosticExport entity) {
    return <String, Object?>{'exportId': entity.exportId};
  }

  ZorphyBoundaryResult<void> validateKey(DiagnosticExport entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'DiagnosticExport',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(DiagnosticExport entity) {
    return _keySegment('exportId', entity.exportId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'exportId', 'expected String');
    }
    return _keySegment('exportId', key);
  }

  Object? keyComponent(DiagnosticExport entity, String field) {
    switch (field) {
      case 'exportId':
        return entity.exportId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['exportId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: DiagnosticExport.exportIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'DiagnosticExport',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<DiagnosticExport, Object?>> get fields {
    return [
      Field<DiagnosticExport, Object?>(
        'exportId',
        (entity) => entity.exportId,
        (entity, value) => entity.copyWith(exportId: value as String),
      ),
      Field<DiagnosticExport, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<DiagnosticExport, Object?>(
        'spanCount',
        (entity) => entity.spanCount,
        (entity, value) => entity.copyWith(spanCount: value as int),
      ),
      Field<DiagnosticExport, Object?>(
        'redactedFields',
        (entity) => entity.redactedFields,
        (entity, value) =>
            entity.copyWith(redactedFields: value as List<String>),
      ),
      Field<DiagnosticExport, Object?>(
        'preservedFields',
        (entity) => entity.preservedFields,
        (entity, value) =>
            entity.copyWith(preservedFields: value as List<String>),
      ),
      Field<DiagnosticExport, Object?>(
        'bundleJson',
        (entity) => entity.bundleJson,
        (entity, value) => entity.copyWith(bundleJson: value as String),
      ),
    ];
  }

  List<ZorphyIndex<DiagnosticExport>> get indexes {
    return const <ZorphyIndex<DiagnosticExport>>[];
  }

  ZorphyPatch<DiagnosticExport> diff(
    DiagnosticExport previous,
    DiagnosticExport next,
  ) {
    return DiagnosticExportPatch.diff(previous, next);
  }

  DiagnosticExport applyPatch(
    DiagnosticExport entity,
    ZorphyPatch<DiagnosticExport> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(DiagnosticExport entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DiagnosticExport> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DiagnosticExport.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<DiagnosticExport>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return DiagnosticExportPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<DiagnosticExport>>>(
          (value) => BoundaryOk<ZorphyPatch<DiagnosticExport>>(value),
          (error) => BoundaryErr<ZorphyPatch<DiagnosticExport>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('exportId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(DiagnosticExport entity) {
    return entity.exportId;
  }

  Field<DiagnosticExport, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<DiagnosticExport> a,
    ZorphyPatch<DiagnosticExport> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<DiagnosticExport> composePatches(
    ZorphyPatch<DiagnosticExport> base,
    ZorphyPatch<DiagnosticExport> next,
  ) {
    return base.compose(next);
  }
}
