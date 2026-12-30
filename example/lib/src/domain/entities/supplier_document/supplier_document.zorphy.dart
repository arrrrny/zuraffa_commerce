// dart format width=80
part of 'supplier_document.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class SupplierDocument
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const SupplierDocument.fromTrusted({
    required this.documentId,
    required this.rawHtml,
    this.markdown,
    required this.outcome,
    this.convertedAt,
  });

  final String documentId;

  final String rawHtml;

  final String? markdown;

  final String outcome;

  final DateTime? convertedAt;

  static const SupplierDocumentLenses lenses = SupplierDocumentLenses();

  static const ZorphySingleKeyDescriptor<SupplierDocument> descriptor =
      _SupplierDocumentDescriptor._();

  static const String documentIdPointer = '/documentId';

  static const String rawHtmlPointer = '/rawHtml';

  static const String markdownPointer = '/markdown';

  static const String outcomePointer = '/outcome';

  static const String convertedAtPointer = '/convertedAt';

  SupplierDocumentCopyWith get copyWith => _SupplierDocumentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupplierDocument &&
        this.documentId == other.documentId &&
        this.rawHtml == other.rawHtml &&
        this.markdown == other.markdown &&
        this.outcome == other.outcome &&
        this.convertedAt == other.convertedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([documentId, rawHtml, markdown, outcome, convertedAt]);

  @override
  String toString() =>
      'SupplierDocument(documentId: ${documentId}, rawHtml: ${rawHtml}, markdown: ${markdown}, outcome: ${outcome}, convertedAt: ${convertedAt})';

  String get principalKey => documentId;

  static ZorphyBoundaryResult<SupplierDocument> fromWire(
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
      return BoundaryErr<SupplierDocument>(
        targetType: 'SupplierDocument',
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
          'documentId',
          'rawHtml',
          'markdown',
          'outcome',
          'convertedAt',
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
    final Object? raw_documentId = rawMap['documentId'];
    final String? _documentId = _boundaryAs<String>(
      raw_documentId,
      documentIdPointer,
      violations,
    );
    final Object? raw_rawHtml = rawMap['rawHtml'];
    final String? _rawHtml = _boundaryAs<String>(
      raw_rawHtml,
      rawHtmlPointer,
      violations,
    );
    final Object? raw_markdown = rawMap['markdown'];
    String? _markdown;
    if (raw_markdown != null) {
      _markdown = _boundaryAs<String>(
        raw_markdown,
        markdownPointer,
        violations,
      );
    }
    final Object? raw_outcome = rawMap['outcome'];
    final String? _outcome = _boundaryAs<String>(
      raw_outcome,
      outcomePointer,
      violations,
    );
    final Object? raw_convertedAt = rawMap['convertedAt'];
    DateTime? _convertedAt;
    if (raw_convertedAt != null) {
      _convertedAt = _boundaryDateTime(
        raw_convertedAt,
        convertedAtPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SupplierDocument>(
        targetType: 'SupplierDocument',
        violations: violations,
      );
    }
    return BoundaryOk<SupplierDocument>(
      SupplierDocument.fromTrusted(
        documentId: _documentId!,
        rawHtml: _rawHtml!,
        markdown: _markdown,
        outcome: _outcome!,
        convertedAt: _convertedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SupplierDocument',
      );
    }
    final map = <String, Object?>{};
    map['documentId'] = this.documentId;
    map['rawHtml'] = this.rawHtml;
    final _markdown = this.markdown;
    if (_markdown != null) {
      map['markdown'] = _markdown;
    }
    map['outcome'] = this.outcome;
    final _convertedAt = this.convertedAt;
    if (_convertedAt != null) {
      map['convertedAt'] = _convertedAt.toIso8601String();
    }
    return map;
  }

  static ZorphyBoundaryResult<SupplierDocument> fromJson(
    Map<String, dynamic> json,
  ) {
    return SupplierDocument.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SupplierDocument].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SupplierDocument, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      documentIdPointer => ZorphyLens<SupplierDocument, Object?>(
        path: documentIdPointer,
        get: (root) => root.documentId,
        set: (root, value) => root.copyWith(documentId: value as String),
      ),
      rawHtmlPointer => ZorphyLens<SupplierDocument, Object?>(
        path: rawHtmlPointer,
        get: (root) => root.rawHtml,
        set: (root, value) => root.copyWith(rawHtml: value as String),
      ),
      markdownPointer => ZorphyLens<SupplierDocument, Object?>(
        path: markdownPointer,
        get: (root) => root.markdown,
        set: (root, value) => root.copyWith(markdown: value as String?),
      ),
      outcomePointer => ZorphyLens<SupplierDocument, Object?>(
        path: outcomePointer,
        get: (root) => root.outcome,
        set: (root, value) => root.copyWith(outcome: value as String),
      ),
      convertedAtPointer => ZorphyLens<SupplierDocument, Object?>(
        path: convertedAtPointer,
        get: (root) => root.convertedAt,
        set: (root, value) => root.copyWith(convertedAt: value as DateTime?),
      ),
      _ => null,
    };
  }
}

abstract interface class SupplierDocumentCopyWith {
  SupplierDocument call({
    String? documentId,
    String? rawHtml,
    Object? markdown = _sentinel,
    String? outcome,
    Object? convertedAt = _sentinel,
  });
}

final class _SupplierDocumentCopyWith implements SupplierDocumentCopyWith {
  const _SupplierDocumentCopyWith(this._value);

  final SupplierDocument _value;

  @override
  SupplierDocument call({
    Object? documentId,
    Object? rawHtml,
    Object? markdown = _sentinel,
    Object? outcome,
    Object? convertedAt = _sentinel,
  }) {
    _value;
    return SupplierDocument.fromTrusted(
      documentId: documentId == null ? _value.documentId : documentId as String,
      rawHtml: rawHtml == null ? _value.rawHtml : rawHtml as String,
      markdown: _zorphyCopyWithIdentical(markdown, _sentinel)
          ? _value.markdown
          : markdown as String?,
      outcome: outcome == null ? _value.outcome : outcome as String,
      convertedAt: _zorphyCopyWithIdentical(convertedAt, _sentinel)
          ? _value.convertedAt
          : convertedAt as DateTime?,
    );
  }
}

final class SupplierDocumentPatch implements ZorphyPatch<SupplierDocument> {
  SupplierDocumentPatch({
    PatchValue<String> documentId = const PatchValue.unchanged(),
    PatchValue<String> rawHtml = const PatchValue.unchanged(),
    PatchValue<String?> markdown = const PatchValue.unchanged(),
    PatchValue<String> outcome = const PatchValue.unchanged(),
    PatchValue<DateTime?> convertedAt = const PatchValue.unchanged(),
  }) : documentId = documentId,
       rawHtml = rawHtml,
       markdown = markdown,
       outcome = outcome,
       convertedAt = convertedAt;

  final PatchValue<String> documentId;

  final PatchValue<String> rawHtml;

  final PatchValue<String?> markdown;

  final PatchValue<String> outcome;

  final PatchValue<DateTime?> convertedAt;

  SupplierDocumentPatch withDocumentId(String value) {
    return SupplierDocumentPatch(
      documentId: PatchValue.set(value),
      rawHtml: this.rawHtml,
      markdown: this.markdown,
      outcome: this.outcome,
      convertedAt: this.convertedAt,
    );
  }

  SupplierDocumentPatch withRawHtml(String value) {
    return SupplierDocumentPatch(
      documentId: this.documentId,
      rawHtml: PatchValue.set(value),
      markdown: this.markdown,
      outcome: this.outcome,
      convertedAt: this.convertedAt,
    );
  }

  SupplierDocumentPatch withMarkdown(String? value) {
    return SupplierDocumentPatch(
      documentId: this.documentId,
      rawHtml: this.rawHtml,
      markdown: PatchValue.set(value),
      outcome: this.outcome,
      convertedAt: this.convertedAt,
    );
  }

  SupplierDocumentPatch withOutcome(String value) {
    return SupplierDocumentPatch(
      documentId: this.documentId,
      rawHtml: this.rawHtml,
      markdown: this.markdown,
      outcome: PatchValue.set(value),
      convertedAt: this.convertedAt,
    );
  }

  SupplierDocumentPatch withConvertedAt(DateTime? value) {
    return SupplierDocumentPatch(
      documentId: this.documentId,
      rawHtml: this.rawHtml,
      markdown: this.markdown,
      outcome: this.outcome,
      convertedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return documentId.isUnchanged &&
        rawHtml.isUnchanged &&
        markdown.isUnchanged &&
        outcome.isUnchanged &&
        convertedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.documentId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupplierDocument.documentIdPointer
            : '${SupplierDocument.documentIdPointer}$pointer',
      );
    }
    for (final pointer in this.rawHtml.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupplierDocument.rawHtmlPointer
            : '${SupplierDocument.rawHtmlPointer}$pointer',
      );
    }
    for (final pointer in this.markdown.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupplierDocument.markdownPointer
            : '${SupplierDocument.markdownPointer}$pointer',
      );
    }
    for (final pointer in this.outcome.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupplierDocument.outcomePointer
            : '${SupplierDocument.outcomePointer}$pointer',
      );
    }
    for (final pointer in this.convertedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupplierDocument.convertedAtPointer
            : '${SupplierDocument.convertedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  SupplierDocument apply(covariant SupplierDocument target) {
    if (isEmpty) return target;
    return target.copyWith(
      documentId: this.documentId.isUnchanged
          ? target.documentId
          : this.documentId.valueOrNull,
      rawHtml: this.rawHtml.isUnchanged
          ? target.rawHtml
          : this.rawHtml.valueOrNull,
      markdown: this.markdown.isUnchanged
          ? target.markdown
          : this.markdown.valueOrNull,
      outcome: this.outcome.isUnchanged
          ? target.outcome
          : this.outcome.valueOrNull,
      convertedAt: this.convertedAt.isUnchanged
          ? target.convertedAt
          : this.convertedAt.valueOrNull,
    );
  }

  @override
  SupplierDocumentPatch compose(ZorphyPatch<SupplierDocument> next) {
    if (next.isEmpty) return this;
    if (next is! SupplierDocumentPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'SupplierDocumentPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return SupplierDocumentPatch(
      documentId: next.documentId.isUnchanged
          ? this.documentId
          : next.documentId,
      rawHtml: next.rawHtml.isUnchanged ? this.rawHtml : next.rawHtml,
      markdown: next.markdown.isUnchanged ? this.markdown : next.markdown,
      outcome: next.outcome.isUnchanged ? this.outcome : next.outcome,
      convertedAt: next.convertedAt.isUnchanged
          ? this.convertedAt
          : next.convertedAt,
    );
  }

  @override
  SupplierDocumentPatch invert(SupplierDocument before) {
    return SupplierDocumentPatch(
      documentId: this.documentId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.documentId),
      rawHtml: this.rawHtml.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.rawHtml),
      markdown: this.markdown.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.markdown),
      outcome: this.outcome.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.outcome),
      convertedAt: this.convertedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.convertedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.documentId.isSet) wire['documentId'] = this.documentId.valueOrNull;
    if (this.rawHtml.isSet) wire['rawHtml'] = this.rawHtml.valueOrNull;
    if (this.markdown.isSet) wire['markdown'] = this.markdown.valueOrNull;
    if (this.outcome.isSet) wire['outcome'] = this.outcome.valueOrNull;
    if (this.convertedAt.isSet)
      wire['convertedAt'] = this.convertedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'SupplierDocument',
      'patchKind': 'SupplierDocument',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static SupplierDocumentPatch diff(
    SupplierDocument previous,
    SupplierDocument next,
  ) {
    if (identical(previous, next)) return SupplierDocumentPatch();
    final patch_documentId = previous.documentId != next.documentId
        ? PatchValue<String>.set(next.documentId)
        : const PatchValue<String>.unchanged();
    final patch_rawHtml = previous.rawHtml != next.rawHtml
        ? PatchValue<String>.set(next.rawHtml)
        : const PatchValue<String>.unchanged();
    final patch_markdown = previous.markdown != next.markdown
        ? PatchValue<String?>.set(next.markdown)
        : const PatchValue<String?>.unchanged();
    final patch_outcome = previous.outcome != next.outcome
        ? PatchValue<String>.set(next.outcome)
        : const PatchValue<String>.unchanged();
    final patch_convertedAt = previous.convertedAt != next.convertedAt
        ? PatchValue<DateTime?>.set(next.convertedAt)
        : const PatchValue<DateTime?>.unchanged();
    return SupplierDocumentPatch(
      documentId: patch_documentId,
      rawHtml: patch_rawHtml,
      markdown: patch_markdown,
      outcome: patch_outcome,
      convertedAt: patch_convertedAt,
    );
  }

  static ZorphyBoundaryResult<SupplierDocumentPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? documentIdValue;
    if (ops != null && ops.containsKey('documentId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['documentId'],
        '$prefix/documentId',
        violations,
      );
      documentIdValue = (() {
        final documentIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/documentId',
          violations,
        );
        return documentIdDecoded == null
            ? null
            : PatchValue<String>.set(documentIdDecoded);
      })();
    }
    PatchValue<String>? rawHtmlValue;
    if (ops != null && ops.containsKey('rawHtml')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['rawHtml'],
        '$prefix/rawHtml',
        violations,
      );
      rawHtmlValue = (() {
        final rawHtmlDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/rawHtml',
          violations,
        );
        return rawHtmlDecoded == null
            ? null
            : PatchValue<String>.set(rawHtmlDecoded);
      })();
    }
    PatchValue<String?>? markdownValue;
    if (ops != null && ops.containsKey('markdown')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['markdown'],
        '$prefix/markdown',
        violations,
      );
      markdownValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final markdownDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/markdown',
          violations,
        );
        return markdownDecoded == null
            ? null
            : PatchValue<String?>.set(markdownDecoded);
      })();
    }
    PatchValue<String>? outcomeValue;
    if (ops != null && ops.containsKey('outcome')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['outcome'],
        '$prefix/outcome',
        violations,
      );
      outcomeValue = (() {
        final outcomeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/outcome',
          violations,
        );
        return outcomeDecoded == null
            ? null
            : PatchValue<String>.set(outcomeDecoded);
      })();
    }
    PatchValue<DateTime?>? convertedAtValue;
    if (ops != null && ops.containsKey('convertedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['convertedAt'],
        '$prefix/convertedAt',
        violations,
      );
      convertedAtValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final convertedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/convertedAt',
          violations,
        );
        return convertedAtDecoded == null
            ? null
            : PatchValue<DateTime?>.set(convertedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SupplierDocumentPatch>(
        targetType: 'SupplierDocumentPatch',
        violations: violations,
      );
    }
    return BoundaryOk<SupplierDocumentPatch>(
      SupplierDocumentPatch(
        documentId: documentIdValue ?? const PatchValue<String>.unchanged(),
        rawHtml: rawHtmlValue ?? const PatchValue<String>.unchanged(),
        markdown: markdownValue ?? const PatchValue<String?>.unchanged(),
        outcome: outcomeValue ?? const PatchValue<String>.unchanged(),
        convertedAt:
            convertedAtValue ?? const PatchValue<DateTime?>.unchanged(),
      ),
    );
  }
}

class SupplierDocumentMockData {
  SupplierDocumentMockData._();

  static SupplierDocument single({int seed = 0, int depth = 0}) {
    return SupplierDocument.fromTrusted(
      documentId: 'documentid-${seed}',
      rawHtml: 'rawhtml-${seed}',
      markdown: 'markdown-${seed}',
      outcome: 'outcome-${seed}',
      convertedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 941)),
    );
  }

  static SupplierDocument? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SupplierDocument> list({int count = 10}) {
    return List<SupplierDocument>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static SupplierDocumentPatch samplePatch() {
    var patch = SupplierDocumentPatch();
    patch = patch.withDocumentId('documentid-${0}');
    patch = patch.withRawHtml('rawhtml-${0}');
    patch = patch.withMarkdown('markdown-${0}');
    patch = patch.withOutcome('outcome-${0}');
    patch = patch.withConvertedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 941)),
    );
    return patch;
  }
}

class SupplierDocumentWireFixtures {
  SupplierDocumentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SupplierDocumentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('documentId'));
    maps.add(Map<String, Object?>.of(base)..['documentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('rawHtml'));
    maps.add(Map<String, Object?>.of(base)..['rawHtml'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['markdown'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('outcome'));
    maps.add(Map<String, Object?>.of(base)..['outcome'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['convertedAt'] = 'not-a-datetime');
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

/// Typed lenses over [SupplierDocument] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SupplierDocument.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SupplierDocumentLenses {
  const SupplierDocumentLenses();

  ZorphyLens<SupplierDocument, String> get documentId =>
      const ZorphyLens<SupplierDocument, String>(
        path: SupplierDocument.documentIdPointer,
        get: _getDocumentId,
        set: _setDocumentId,
      );

  static String _getDocumentId(SupplierDocument root) => root.documentId;

  static SupplierDocument _setDocumentId(SupplierDocument root, String value) =>
      root.copyWith(documentId: value);

  ZorphyLens<SupplierDocument, String> get rawHtml =>
      const ZorphyLens<SupplierDocument, String>(
        path: SupplierDocument.rawHtmlPointer,
        get: _getRawHtml,
        set: _setRawHtml,
      );

  static String _getRawHtml(SupplierDocument root) => root.rawHtml;

  static SupplierDocument _setRawHtml(SupplierDocument root, String value) =>
      root.copyWith(rawHtml: value);

  ZorphyLens<SupplierDocument, String?> get markdown =>
      const ZorphyLens<SupplierDocument, String?>(
        path: SupplierDocument.markdownPointer,
        get: _getMarkdown,
        set: _setMarkdown,
      );

  static String? _getMarkdown(SupplierDocument root) => root.markdown;

  static SupplierDocument _setMarkdown(SupplierDocument root, String? value) =>
      root.copyWith(markdown: value);

  ZorphyLens<SupplierDocument, String> get outcome =>
      const ZorphyLens<SupplierDocument, String>(
        path: SupplierDocument.outcomePointer,
        get: _getOutcome,
        set: _setOutcome,
      );

  static String _getOutcome(SupplierDocument root) => root.outcome;

  static SupplierDocument _setOutcome(SupplierDocument root, String value) =>
      root.copyWith(outcome: value);

  ZorphyLens<SupplierDocument, DateTime?> get convertedAt =>
      const ZorphyLens<SupplierDocument, DateTime?>(
        path: SupplierDocument.convertedAtPointer,
        get: _getConvertedAt,
        set: _setConvertedAt,
      );

  static DateTime? _getConvertedAt(SupplierDocument root) => root.convertedAt;

  static SupplierDocument _setConvertedAt(
    SupplierDocument root,
    DateTime? value,
  ) => root.copyWith(convertedAt: value);
}

/// Typed field descriptors over [SupplierDocument] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SupplierDocumentFields.all`.
abstract final class SupplierDocumentFields {
  static const ZorphyField<SupplierDocument, String> documentId =
      ZorphyField<SupplierDocument, String>(
        name: 'documentId',
        jsonKey: 'documentId',
        pointer: SupplierDocument.documentIdPointer,
        get: _getDocumentId,
        set: _setDocumentId,
      );

  static const ZorphyField<SupplierDocument, String> rawHtml =
      ZorphyField<SupplierDocument, String>(
        name: 'rawHtml',
        jsonKey: 'rawHtml',
        pointer: SupplierDocument.rawHtmlPointer,
        get: _getRawHtml,
        set: _setRawHtml,
      );

  static const ZorphyField<SupplierDocument, String?> markdown =
      ZorphyField<SupplierDocument, String?>(
        name: 'markdown',
        jsonKey: 'markdown',
        pointer: SupplierDocument.markdownPointer,
        get: _getMarkdown,
        set: _setMarkdown,
      );

  static const ZorphyField<SupplierDocument, String> outcome =
      ZorphyField<SupplierDocument, String>(
        name: 'outcome',
        jsonKey: 'outcome',
        pointer: SupplierDocument.outcomePointer,
        get: _getOutcome,
        set: _setOutcome,
      );

  static const ZorphyField<SupplierDocument, DateTime?> convertedAt =
      ZorphyField<SupplierDocument, DateTime?>(
        name: 'convertedAt',
        jsonKey: 'convertedAt',
        pointer: SupplierDocument.convertedAtPointer,
        get: _getConvertedAt,
        set: _setConvertedAt,
      );

  static final List<ZorphyField<SupplierDocument, Object?>> all =
      List.unmodifiable([
        documentId.asObject,
        rawHtml.asObject,
        markdown.asObject,
        outcome.asObject,
        convertedAt.asObject,
      ]);

  static String _getDocumentId(SupplierDocument root) => root.documentId;

  static SupplierDocument _setDocumentId(SupplierDocument root, String value) =>
      root.copyWith(documentId: value);

  static String _getRawHtml(SupplierDocument root) => root.rawHtml;

  static SupplierDocument _setRawHtml(SupplierDocument root, String value) =>
      root.copyWith(rawHtml: value);

  static String? _getMarkdown(SupplierDocument root) => root.markdown;

  static SupplierDocument _setMarkdown(SupplierDocument root, String? value) =>
      root.copyWith(markdown: value);

  static String _getOutcome(SupplierDocument root) => root.outcome;

  static SupplierDocument _setOutcome(SupplierDocument root, String value) =>
      root.copyWith(outcome: value);

  static DateTime? _getConvertedAt(SupplierDocument root) => root.convertedAt;

  static SupplierDocument _setConvertedAt(
    SupplierDocument root,
    DateTime? value,
  ) => root.copyWith(convertedAt: value);
}

/// The reflection-free descriptor for [SupplierDocument] (issue #251).
final class _SupplierDocumentDescriptor
    implements
        ZorphySingleKeyDescriptor<SupplierDocument>,
        ZorphyPatchWireDecodable<SupplierDocument>,
        ZorphyKeyMapDigestible<SupplierDocument>,
        ZorphySingleKeyDigestible<SupplierDocument> {
  const _SupplierDocumentDescriptor._();

  String get typeName {
    return 'SupplierDocument';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<SupplierDocument, Object?>> get principalKeyFields {
    return [
      Field<SupplierDocument, Object?>(
        'documentId',
        (entity) => entity.documentId,
        (entity, value) => entity.copyWith(documentId: value as String),
      ),
    ];
  }

  Field<SupplierDocument, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(SupplierDocument entity) {
    return <String, Object?>{'documentId': entity.documentId};
  }

  ZorphyBoundaryResult<void> validateKey(SupplierDocument entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'SupplierDocument',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(SupplierDocument entity) {
    return _keySegment('documentId', entity.documentId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'documentId', 'expected String');
    }
    return _keySegment('documentId', key);
  }

  Object? keyComponent(SupplierDocument entity, String field) {
    switch (field) {
      case 'documentId':
        return entity.documentId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['documentId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: SupplierDocument.documentIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'SupplierDocument',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<SupplierDocument, Object?>> get fields {
    return [
      Field<SupplierDocument, Object?>(
        'documentId',
        (entity) => entity.documentId,
        (entity, value) => entity.copyWith(documentId: value as String),
      ),
      Field<SupplierDocument, Object?>(
        'rawHtml',
        (entity) => entity.rawHtml,
        (entity, value) => entity.copyWith(rawHtml: value as String),
      ),
      Field<SupplierDocument, Object?>(
        'markdown',
        (entity) => entity.markdown,
        (entity, value) => entity.copyWith(markdown: value as String?),
      ),
      Field<SupplierDocument, Object?>(
        'outcome',
        (entity) => entity.outcome,
        (entity, value) => entity.copyWith(outcome: value as String),
      ),
      Field<SupplierDocument, Object?>(
        'convertedAt',
        (entity) => entity.convertedAt,
        (entity, value) => entity.copyWith(convertedAt: value as DateTime?),
      ),
    ];
  }

  List<ZorphyIndex<SupplierDocument>> get indexes {
    return const <ZorphyIndex<SupplierDocument>>[];
  }

  ZorphyPatch<SupplierDocument> diff(
    SupplierDocument previous,
    SupplierDocument next,
  ) {
    return SupplierDocumentPatch.diff(previous, next);
  }

  SupplierDocument applyPatch(
    SupplierDocument entity,
    ZorphyPatch<SupplierDocument> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(SupplierDocument entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SupplierDocument> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SupplierDocument.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<SupplierDocument>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return SupplierDocumentPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<SupplierDocument>>>(
          (value) => BoundaryOk<ZorphyPatch<SupplierDocument>>(value),
          (error) => BoundaryErr<ZorphyPatch<SupplierDocument>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('documentId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(SupplierDocument entity) {
    return entity.documentId;
  }

  Field<SupplierDocument, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<SupplierDocument> a,
    ZorphyPatch<SupplierDocument> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<SupplierDocument> composePatches(
    ZorphyPatch<SupplierDocument> base,
    ZorphyPatch<SupplierDocument> next,
  ) {
    return base.compose(next);
  }
}
