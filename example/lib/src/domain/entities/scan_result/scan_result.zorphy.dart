// dart format width=80
part of 'scan_result.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ScanResult
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const ScanResult.fromTrusted({
    required this.scanResultId,
    required this.kind,
    required this.rawText,
    required this.confidence,
    this.parsedTotalMinor,
    this.parsedGiftCode,
    this.parsedSku,
    required this.scannedAt,
  });

  final String scanResultId;

  final String kind;

  final String rawText;

  final double confidence;

  final int? parsedTotalMinor;

  final String? parsedGiftCode;

  final String? parsedSku;

  final DateTime scannedAt;

  static const ScanResultLenses lenses = ScanResultLenses();

  static const ZorphySingleKeyDescriptor<ScanResult> descriptor =
      _ScanResultDescriptor._();

  static const String scanResultIdPointer = '/scanResultId';

  static const String kindPointer = '/kind';

  static const String rawTextPointer = '/rawText';

  static const String confidencePointer = '/confidence';

  static const String parsedTotalMinorPointer = '/parsedTotalMinor';

  static const String parsedGiftCodePointer = '/parsedGiftCode';

  static const String parsedSkuPointer = '/parsedSku';

  static const String scannedAtPointer = '/scannedAt';

  ScanResultCopyWith get copyWith => _ScanResultCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScanResult &&
        this.scanResultId == other.scanResultId &&
        this.kind == other.kind &&
        this.rawText == other.rawText &&
        this.confidence == other.confidence &&
        this.parsedTotalMinor == other.parsedTotalMinor &&
        this.parsedGiftCode == other.parsedGiftCode &&
        this.parsedSku == other.parsedSku &&
        this.scannedAt == other.scannedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    scanResultId,
    kind,
    rawText,
    confidence,
    parsedTotalMinor,
    parsedGiftCode,
    parsedSku,
    scannedAt,
  ]);

  @override
  String toString() =>
      'ScanResult(scanResultId: ${scanResultId}, kind: ${kind}, rawText: ${rawText}, confidence: ${confidence}, parsedTotalMinor: ${parsedTotalMinor}, parsedGiftCode: ${parsedGiftCode}, parsedSku: ${parsedSku}, scannedAt: ${scannedAt})';

  String get principalKey => scanResultId;

  static ZorphyBoundaryResult<ScanResult> fromWire(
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
      return BoundaryErr<ScanResult>(
        targetType: 'ScanResult',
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
          'scanResultId',
          'kind',
          'rawText',
          'confidence',
          'parsedTotalMinor',
          'parsedGiftCode',
          'parsedSku',
          'scannedAt',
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
    final Object? raw_scanResultId = rawMap['scanResultId'];
    final String? _scanResultId = _boundaryAs<String>(
      raw_scanResultId,
      scanResultIdPointer,
      violations,
    );
    final Object? raw_kind = rawMap['kind'];
    final String? _kind = _boundaryAs<String>(
      raw_kind,
      kindPointer,
      violations,
    );
    final Object? raw_rawText = rawMap['rawText'];
    final String? _rawText = _boundaryAs<String>(
      raw_rawText,
      rawTextPointer,
      violations,
    );
    final Object? raw_confidence = rawMap['confidence'];
    final double? _confidence = _boundaryDouble(
      raw_confidence,
      confidencePointer,
      violations,
    );
    final Object? raw_parsedTotalMinor = rawMap['parsedTotalMinor'];
    int? _parsedTotalMinor;
    if (raw_parsedTotalMinor != null) {
      _parsedTotalMinor = _boundaryAs<int>(
        raw_parsedTotalMinor,
        parsedTotalMinorPointer,
        violations,
      );
    }
    final Object? raw_parsedGiftCode = rawMap['parsedGiftCode'];
    String? _parsedGiftCode;
    if (raw_parsedGiftCode != null) {
      _parsedGiftCode = _boundaryAs<String>(
        raw_parsedGiftCode,
        parsedGiftCodePointer,
        violations,
      );
    }
    final Object? raw_parsedSku = rawMap['parsedSku'];
    String? _parsedSku;
    if (raw_parsedSku != null) {
      _parsedSku = _boundaryAs<String>(
        raw_parsedSku,
        parsedSkuPointer,
        violations,
      );
    }
    final Object? raw_scannedAt = rawMap['scannedAt'];
    final DateTime? _scannedAt = _boundaryDateTime(
      raw_scannedAt,
      scannedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ScanResult>(
        targetType: 'ScanResult',
        violations: violations,
      );
    }
    return BoundaryOk<ScanResult>(
      ScanResult.fromTrusted(
        scanResultId: _scanResultId!,
        kind: _kind!,
        rawText: _rawText!,
        confidence: _confidence!,
        parsedTotalMinor: _parsedTotalMinor,
        parsedGiftCode: _parsedGiftCode,
        parsedSku: _parsedSku,
        scannedAt: _scannedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ScanResult',
      );
    }
    final map = <String, Object?>{};
    map['scanResultId'] = this.scanResultId;
    map['kind'] = this.kind;
    map['rawText'] = this.rawText;
    map['confidence'] = this.confidence;
    final _parsedTotalMinor = this.parsedTotalMinor;
    if (_parsedTotalMinor != null) {
      map['parsedTotalMinor'] = _parsedTotalMinor;
    }
    final _parsedGiftCode = this.parsedGiftCode;
    if (_parsedGiftCode != null) {
      map['parsedGiftCode'] = _parsedGiftCode;
    }
    final _parsedSku = this.parsedSku;
    if (_parsedSku != null) {
      map['parsedSku'] = _parsedSku;
    }
    map['scannedAt'] = this.scannedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ScanResult> fromJson(Map<String, dynamic> json) {
    return ScanResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ScanResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ScanResult, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      scanResultIdPointer => ZorphyLens<ScanResult, Object?>(
        path: scanResultIdPointer,
        get: (root) => root.scanResultId,
        set: (root, value) => root.copyWith(scanResultId: value as String),
      ),
      kindPointer => ZorphyLens<ScanResult, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) => root.copyWith(kind: value as String),
      ),
      rawTextPointer => ZorphyLens<ScanResult, Object?>(
        path: rawTextPointer,
        get: (root) => root.rawText,
        set: (root, value) => root.copyWith(rawText: value as String),
      ),
      confidencePointer => ZorphyLens<ScanResult, Object?>(
        path: confidencePointer,
        get: (root) => root.confidence,
        set: (root, value) => root.copyWith(confidence: value as double),
      ),
      parsedTotalMinorPointer => ZorphyLens<ScanResult, Object?>(
        path: parsedTotalMinorPointer,
        get: (root) => root.parsedTotalMinor,
        set: (root, value) => root.copyWith(parsedTotalMinor: value as int?),
      ),
      parsedGiftCodePointer => ZorphyLens<ScanResult, Object?>(
        path: parsedGiftCodePointer,
        get: (root) => root.parsedGiftCode,
        set: (root, value) => root.copyWith(parsedGiftCode: value as String?),
      ),
      parsedSkuPointer => ZorphyLens<ScanResult, Object?>(
        path: parsedSkuPointer,
        get: (root) => root.parsedSku,
        set: (root, value) => root.copyWith(parsedSku: value as String?),
      ),
      scannedAtPointer => ZorphyLens<ScanResult, Object?>(
        path: scannedAtPointer,
        get: (root) => root.scannedAt,
        set: (root, value) => root.copyWith(scannedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ScanResultCopyWith {
  ScanResult call({
    String? scanResultId,
    String? kind,
    String? rawText,
    double? confidence,
    Object? parsedTotalMinor = _sentinel,
    Object? parsedGiftCode = _sentinel,
    Object? parsedSku = _sentinel,
    DateTime? scannedAt,
  });
}

final class _ScanResultCopyWith implements ScanResultCopyWith {
  const _ScanResultCopyWith(this._value);

  final ScanResult _value;

  @override
  ScanResult call({
    Object? scanResultId,
    Object? kind,
    Object? rawText,
    Object? confidence,
    Object? parsedTotalMinor = _sentinel,
    Object? parsedGiftCode = _sentinel,
    Object? parsedSku = _sentinel,
    Object? scannedAt,
  }) {
    _value;
    return ScanResult.fromTrusted(
      scanResultId: scanResultId == null
          ? _value.scanResultId
          : scanResultId as String,
      kind: kind == null ? _value.kind : kind as String,
      rawText: rawText == null ? _value.rawText : rawText as String,
      confidence: confidence == null ? _value.confidence : confidence as double,
      parsedTotalMinor: _zorphyCopyWithIdentical(parsedTotalMinor, _sentinel)
          ? _value.parsedTotalMinor
          : parsedTotalMinor as int?,
      parsedGiftCode: _zorphyCopyWithIdentical(parsedGiftCode, _sentinel)
          ? _value.parsedGiftCode
          : parsedGiftCode as String?,
      parsedSku: _zorphyCopyWithIdentical(parsedSku, _sentinel)
          ? _value.parsedSku
          : parsedSku as String?,
      scannedAt: scannedAt == null ? _value.scannedAt : scannedAt as DateTime,
    );
  }
}

final class ScanResultPatch implements ZorphyPatch<ScanResult> {
  ScanResultPatch({
    PatchValue<String> scanResultId = const PatchValue.unchanged(),
    PatchValue<String> kind = const PatchValue.unchanged(),
    PatchValue<String> rawText = const PatchValue.unchanged(),
    PatchValue<double> confidence = const PatchValue.unchanged(),
    PatchValue<int?> parsedTotalMinor = const PatchValue.unchanged(),
    PatchValue<String?> parsedGiftCode = const PatchValue.unchanged(),
    PatchValue<String?> parsedSku = const PatchValue.unchanged(),
    PatchValue<DateTime> scannedAt = const PatchValue.unchanged(),
  }) : scanResultId = scanResultId,
       kind = kind,
       rawText = rawText,
       confidence = confidence,
       parsedTotalMinor = parsedTotalMinor,
       parsedGiftCode = parsedGiftCode,
       parsedSku = parsedSku,
       scannedAt = scannedAt;

  final PatchValue<String> scanResultId;

  final PatchValue<String> kind;

  final PatchValue<String> rawText;

  final PatchValue<double> confidence;

  final PatchValue<int?> parsedTotalMinor;

  final PatchValue<String?> parsedGiftCode;

  final PatchValue<String?> parsedSku;

  final PatchValue<DateTime> scannedAt;

  ScanResultPatch withScanResultId(String value) {
    return ScanResultPatch(
      scanResultId: PatchValue.set(value),
      kind: this.kind,
      rawText: this.rawText,
      confidence: this.confidence,
      parsedTotalMinor: this.parsedTotalMinor,
      parsedGiftCode: this.parsedGiftCode,
      parsedSku: this.parsedSku,
      scannedAt: this.scannedAt,
    );
  }

  ScanResultPatch withKind(String value) {
    return ScanResultPatch(
      scanResultId: this.scanResultId,
      kind: PatchValue.set(value),
      rawText: this.rawText,
      confidence: this.confidence,
      parsedTotalMinor: this.parsedTotalMinor,
      parsedGiftCode: this.parsedGiftCode,
      parsedSku: this.parsedSku,
      scannedAt: this.scannedAt,
    );
  }

  ScanResultPatch withRawText(String value) {
    return ScanResultPatch(
      scanResultId: this.scanResultId,
      kind: this.kind,
      rawText: PatchValue.set(value),
      confidence: this.confidence,
      parsedTotalMinor: this.parsedTotalMinor,
      parsedGiftCode: this.parsedGiftCode,
      parsedSku: this.parsedSku,
      scannedAt: this.scannedAt,
    );
  }

  ScanResultPatch withConfidence(double value) {
    return ScanResultPatch(
      scanResultId: this.scanResultId,
      kind: this.kind,
      rawText: this.rawText,
      confidence: PatchValue.set(value),
      parsedTotalMinor: this.parsedTotalMinor,
      parsedGiftCode: this.parsedGiftCode,
      parsedSku: this.parsedSku,
      scannedAt: this.scannedAt,
    );
  }

  ScanResultPatch withParsedTotalMinor(int? value) {
    return ScanResultPatch(
      scanResultId: this.scanResultId,
      kind: this.kind,
      rawText: this.rawText,
      confidence: this.confidence,
      parsedTotalMinor: PatchValue.set(value),
      parsedGiftCode: this.parsedGiftCode,
      parsedSku: this.parsedSku,
      scannedAt: this.scannedAt,
    );
  }

  ScanResultPatch withParsedGiftCode(String? value) {
    return ScanResultPatch(
      scanResultId: this.scanResultId,
      kind: this.kind,
      rawText: this.rawText,
      confidence: this.confidence,
      parsedTotalMinor: this.parsedTotalMinor,
      parsedGiftCode: PatchValue.set(value),
      parsedSku: this.parsedSku,
      scannedAt: this.scannedAt,
    );
  }

  ScanResultPatch withParsedSku(String? value) {
    return ScanResultPatch(
      scanResultId: this.scanResultId,
      kind: this.kind,
      rawText: this.rawText,
      confidence: this.confidence,
      parsedTotalMinor: this.parsedTotalMinor,
      parsedGiftCode: this.parsedGiftCode,
      parsedSku: PatchValue.set(value),
      scannedAt: this.scannedAt,
    );
  }

  ScanResultPatch withScannedAt(DateTime value) {
    return ScanResultPatch(
      scanResultId: this.scanResultId,
      kind: this.kind,
      rawText: this.rawText,
      confidence: this.confidence,
      parsedTotalMinor: this.parsedTotalMinor,
      parsedGiftCode: this.parsedGiftCode,
      parsedSku: this.parsedSku,
      scannedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return scanResultId.isUnchanged &&
        kind.isUnchanged &&
        rawText.isUnchanged &&
        confidence.isUnchanged &&
        parsedTotalMinor.isUnchanged &&
        parsedGiftCode.isUnchanged &&
        parsedSku.isUnchanged &&
        scannedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.scanResultId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.scanResultIdPointer
            : '${ScanResult.scanResultIdPointer}$pointer',
      );
    }
    for (final pointer in this.kind.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.kindPointer
            : '${ScanResult.kindPointer}$pointer',
      );
    }
    for (final pointer in this.rawText.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.rawTextPointer
            : '${ScanResult.rawTextPointer}$pointer',
      );
    }
    for (final pointer in this.confidence.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.confidencePointer
            : '${ScanResult.confidencePointer}$pointer',
      );
    }
    for (final pointer in this.parsedTotalMinor.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.parsedTotalMinorPointer
            : '${ScanResult.parsedTotalMinorPointer}$pointer',
      );
    }
    for (final pointer in this.parsedGiftCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.parsedGiftCodePointer
            : '${ScanResult.parsedGiftCodePointer}$pointer',
      );
    }
    for (final pointer in this.parsedSku.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.parsedSkuPointer
            : '${ScanResult.parsedSkuPointer}$pointer',
      );
    }
    for (final pointer in this.scannedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ScanResult.scannedAtPointer
            : '${ScanResult.scannedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ScanResult apply(covariant ScanResult target) {
    if (isEmpty) return target;
    return target.copyWith(
      scanResultId: this.scanResultId.isUnchanged
          ? target.scanResultId
          : this.scanResultId.valueOrNull,
      kind: this.kind.isUnchanged ? target.kind : this.kind.valueOrNull,
      rawText: this.rawText.isUnchanged
          ? target.rawText
          : this.rawText.valueOrNull,
      confidence: this.confidence.isUnchanged
          ? target.confidence
          : this.confidence.valueOrNull,
      parsedTotalMinor: this.parsedTotalMinor.isUnchanged
          ? target.parsedTotalMinor
          : this.parsedTotalMinor.valueOrNull,
      parsedGiftCode: this.parsedGiftCode.isUnchanged
          ? target.parsedGiftCode
          : this.parsedGiftCode.valueOrNull,
      parsedSku: this.parsedSku.isUnchanged
          ? target.parsedSku
          : this.parsedSku.valueOrNull,
      scannedAt: this.scannedAt.isUnchanged
          ? target.scannedAt
          : this.scannedAt.valueOrNull,
    );
  }

  @override
  ScanResultPatch compose(ZorphyPatch<ScanResult> next) {
    if (next.isEmpty) return this;
    if (next is! ScanResultPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ScanResultPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ScanResultPatch(
      scanResultId: next.scanResultId.isUnchanged
          ? this.scanResultId
          : next.scanResultId,
      kind: next.kind.isUnchanged ? this.kind : next.kind,
      rawText: next.rawText.isUnchanged ? this.rawText : next.rawText,
      confidence: next.confidence.isUnchanged
          ? this.confidence
          : next.confidence,
      parsedTotalMinor: next.parsedTotalMinor.isUnchanged
          ? this.parsedTotalMinor
          : next.parsedTotalMinor,
      parsedGiftCode: next.parsedGiftCode.isUnchanged
          ? this.parsedGiftCode
          : next.parsedGiftCode,
      parsedSku: next.parsedSku.isUnchanged ? this.parsedSku : next.parsedSku,
      scannedAt: next.scannedAt.isUnchanged ? this.scannedAt : next.scannedAt,
    );
  }

  @override
  ScanResultPatch invert(ScanResult before) {
    return ScanResultPatch(
      scanResultId: this.scanResultId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.scanResultId),
      kind: this.kind.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.kind),
      rawText: this.rawText.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.rawText),
      confidence: this.confidence.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.confidence),
      parsedTotalMinor: this.parsedTotalMinor.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parsedTotalMinor),
      parsedGiftCode: this.parsedGiftCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parsedGiftCode),
      parsedSku: this.parsedSku.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parsedSku),
      scannedAt: this.scannedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.scannedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.scanResultId.isSet)
      wire['scanResultId'] = this.scanResultId.valueOrNull;
    if (this.kind.isSet) wire['kind'] = this.kind.valueOrNull;
    if (this.rawText.isSet) wire['rawText'] = this.rawText.valueOrNull;
    if (this.confidence.isSet) wire['confidence'] = this.confidence.valueOrNull;
    if (this.parsedTotalMinor.isSet)
      wire['parsedTotalMinor'] = this.parsedTotalMinor.valueOrNull;
    if (this.parsedGiftCode.isSet)
      wire['parsedGiftCode'] = this.parsedGiftCode.valueOrNull;
    if (this.parsedSku.isSet) wire['parsedSku'] = this.parsedSku.valueOrNull;
    if (this.scannedAt.isSet)
      wire['scannedAt'] = this.scannedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ScanResult',
      'patchKind': 'ScanResult',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ScanResultPatch diff(ScanResult previous, ScanResult next) {
    if (identical(previous, next)) return ScanResultPatch();
    final patch_scanResultId = previous.scanResultId != next.scanResultId
        ? PatchValue<String>.set(next.scanResultId)
        : const PatchValue<String>.unchanged();
    final patch_kind = previous.kind != next.kind
        ? PatchValue<String>.set(next.kind)
        : const PatchValue<String>.unchanged();
    final patch_rawText = previous.rawText != next.rawText
        ? PatchValue<String>.set(next.rawText)
        : const PatchValue<String>.unchanged();
    final patch_confidence = previous.confidence != next.confidence
        ? PatchValue<double>.set(next.confidence)
        : const PatchValue<double>.unchanged();
    final patch_parsedTotalMinor =
        previous.parsedTotalMinor != next.parsedTotalMinor
        ? PatchValue<int?>.set(next.parsedTotalMinor)
        : const PatchValue<int?>.unchanged();
    final patch_parsedGiftCode = previous.parsedGiftCode != next.parsedGiftCode
        ? PatchValue<String?>.set(next.parsedGiftCode)
        : const PatchValue<String?>.unchanged();
    final patch_parsedSku = previous.parsedSku != next.parsedSku
        ? PatchValue<String?>.set(next.parsedSku)
        : const PatchValue<String?>.unchanged();
    final patch_scannedAt = previous.scannedAt != next.scannedAt
        ? PatchValue<DateTime>.set(next.scannedAt)
        : const PatchValue<DateTime>.unchanged();
    return ScanResultPatch(
      scanResultId: patch_scanResultId,
      kind: patch_kind,
      rawText: patch_rawText,
      confidence: patch_confidence,
      parsedTotalMinor: patch_parsedTotalMinor,
      parsedGiftCode: patch_parsedGiftCode,
      parsedSku: patch_parsedSku,
      scannedAt: patch_scannedAt,
    );
  }

  static ZorphyBoundaryResult<ScanResultPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? scanResultIdValue;
    if (ops != null && ops.containsKey('scanResultId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['scanResultId'],
        '$prefix/scanResultId',
        violations,
      );
      scanResultIdValue = (() {
        final scanResultIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/scanResultId',
          violations,
        );
        return scanResultIdDecoded == null
            ? null
            : PatchValue<String>.set(scanResultIdDecoded);
      })();
    }
    PatchValue<String>? kindValue;
    if (ops != null && ops.containsKey('kind')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['kind'],
        '$prefix/kind',
        violations,
      );
      kindValue = (() {
        final kindDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/kind',
          violations,
        );
        return kindDecoded == null ? null : PatchValue<String>.set(kindDecoded);
      })();
    }
    PatchValue<String>? rawTextValue;
    if (ops != null && ops.containsKey('rawText')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['rawText'],
        '$prefix/rawText',
        violations,
      );
      rawTextValue = (() {
        final rawTextDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/rawText',
          violations,
        );
        return rawTextDecoded == null
            ? null
            : PatchValue<String>.set(rawTextDecoded);
      })();
    }
    PatchValue<double>? confidenceValue;
    if (ops != null && ops.containsKey('confidence')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['confidence'],
        '$prefix/confidence',
        violations,
      );
      confidenceValue = (() {
        final confidenceDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/confidence',
          violations,
        );
        return confidenceDecoded == null
            ? null
            : PatchValue<double>.set(confidenceDecoded);
      })();
    }
    PatchValue<int?>? parsedTotalMinorValue;
    if (ops != null && ops.containsKey('parsedTotalMinor')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parsedTotalMinor'],
        '$prefix/parsedTotalMinor',
        violations,
      );
      parsedTotalMinorValue = (() {
        if (rawValue == null) return PatchValue<int?>.set(null);
        final parsedTotalMinorDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/parsedTotalMinor',
          violations,
        );
        return parsedTotalMinorDecoded == null
            ? null
            : PatchValue<int?>.set(parsedTotalMinorDecoded);
      })();
    }
    PatchValue<String?>? parsedGiftCodeValue;
    if (ops != null && ops.containsKey('parsedGiftCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parsedGiftCode'],
        '$prefix/parsedGiftCode',
        violations,
      );
      parsedGiftCodeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final parsedGiftCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/parsedGiftCode',
          violations,
        );
        return parsedGiftCodeDecoded == null
            ? null
            : PatchValue<String?>.set(parsedGiftCodeDecoded);
      })();
    }
    PatchValue<String?>? parsedSkuValue;
    if (ops != null && ops.containsKey('parsedSku')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parsedSku'],
        '$prefix/parsedSku',
        violations,
      );
      parsedSkuValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final parsedSkuDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/parsedSku',
          violations,
        );
        return parsedSkuDecoded == null
            ? null
            : PatchValue<String?>.set(parsedSkuDecoded);
      })();
    }
    PatchValue<DateTime>? scannedAtValue;
    if (ops != null && ops.containsKey('scannedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['scannedAt'],
        '$prefix/scannedAt',
        violations,
      );
      scannedAtValue = (() {
        final scannedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/scannedAt',
          violations,
        );
        return scannedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(scannedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ScanResultPatch>(
        targetType: 'ScanResultPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ScanResultPatch>(
      ScanResultPatch(
        scanResultId: scanResultIdValue ?? const PatchValue<String>.unchanged(),
        kind: kindValue ?? const PatchValue<String>.unchanged(),
        rawText: rawTextValue ?? const PatchValue<String>.unchanged(),
        confidence: confidenceValue ?? const PatchValue<double>.unchanged(),
        parsedTotalMinor:
            parsedTotalMinorValue ?? const PatchValue<int?>.unchanged(),
        parsedGiftCode:
            parsedGiftCodeValue ?? const PatchValue<String?>.unchanged(),
        parsedSku: parsedSkuValue ?? const PatchValue<String?>.unchanged(),
        scannedAt: scannedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ScanResultMockData {
  ScanResultMockData._();

  static ScanResult single({int seed = 0, int depth = 0}) {
    return ScanResult.fromTrusted(
      scanResultId: 'scanresultid-${seed}',
      kind: 'kind-${seed}',
      rawText: 'rawtext-${seed}',
      confidence: (seed % 97 + 778).toDouble() + 0.5,
      parsedTotalMinor: seed % 97 + 562,
      parsedGiftCode: 'parsedgiftcode-${seed}',
      parsedSku: 'parsedsku-${seed}',
      scannedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 803)),
    );
  }

  static ScanResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ScanResult> list({int count = 10}) {
    return List<ScanResult>.generate(count, (index) => single(seed: index));
  }

  static ScanResultPatch samplePatch() {
    var patch = ScanResultPatch();
    patch = patch.withScanResultId('scanresultid-${0}');
    patch = patch.withKind('kind-${0}');
    patch = patch.withRawText('rawtext-${0}');
    patch = patch.withConfidence((0 % 97 + 778).toDouble() + 0.5);
    patch = patch.withParsedTotalMinor(0 % 97 + 562);
    patch = patch.withParsedGiftCode('parsedgiftcode-${0}');
    patch = patch.withParsedSku('parsedsku-${0}');
    patch = patch.withScannedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 803)),
    );
    return patch;
  }
}

class ScanResultWireFixtures {
  ScanResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ScanResultMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('scanResultId'));
    maps.add(Map<String, Object?>.of(base)..['scanResultId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('kind'));
    maps.add(Map<String, Object?>.of(base)..['kind'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('rawText'));
    maps.add(Map<String, Object?>.of(base)..['rawText'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('confidence'));
    maps.add(Map<String, Object?>.of(base)..['confidence'] = 'not-a-number');
    maps.add(
      Map<String, Object?>.of(base)..['parsedTotalMinor'] = 'not-an-int',
    );
    maps.add(Map<String, Object?>.of(base)..['parsedGiftCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['parsedSku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('scannedAt'));
    maps.add(Map<String, Object?>.of(base)..['scannedAt'] = 'not-a-datetime');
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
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

/// Typed lenses over [ScanResult] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ScanResult.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ScanResultLenses {
  const ScanResultLenses();

  ZorphyLens<ScanResult, String> get scanResultId =>
      const ZorphyLens<ScanResult, String>(
        path: ScanResult.scanResultIdPointer,
        get: _getScanResultId,
        set: _setScanResultId,
      );

  static String _getScanResultId(ScanResult root) => root.scanResultId;

  static ScanResult _setScanResultId(ScanResult root, String value) =>
      root.copyWith(scanResultId: value);

  ZorphyLens<ScanResult, String> get kind =>
      const ZorphyLens<ScanResult, String>(
        path: ScanResult.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static String _getKind(ScanResult root) => root.kind;

  static ScanResult _setKind(ScanResult root, String value) =>
      root.copyWith(kind: value);

  ZorphyLens<ScanResult, String> get rawText =>
      const ZorphyLens<ScanResult, String>(
        path: ScanResult.rawTextPointer,
        get: _getRawText,
        set: _setRawText,
      );

  static String _getRawText(ScanResult root) => root.rawText;

  static ScanResult _setRawText(ScanResult root, String value) =>
      root.copyWith(rawText: value);

  ZorphyLens<ScanResult, double> get confidence =>
      const ZorphyLens<ScanResult, double>(
        path: ScanResult.confidencePointer,
        get: _getConfidence,
        set: _setConfidence,
      );

  static double _getConfidence(ScanResult root) => root.confidence;

  static ScanResult _setConfidence(ScanResult root, double value) =>
      root.copyWith(confidence: value);

  ZorphyLens<ScanResult, int?> get parsedTotalMinor =>
      const ZorphyLens<ScanResult, int?>(
        path: ScanResult.parsedTotalMinorPointer,
        get: _getParsedTotalMinor,
        set: _setParsedTotalMinor,
      );

  static int? _getParsedTotalMinor(ScanResult root) => root.parsedTotalMinor;

  static ScanResult _setParsedTotalMinor(ScanResult root, int? value) =>
      root.copyWith(parsedTotalMinor: value);

  ZorphyLens<ScanResult, String?> get parsedGiftCode =>
      const ZorphyLens<ScanResult, String?>(
        path: ScanResult.parsedGiftCodePointer,
        get: _getParsedGiftCode,
        set: _setParsedGiftCode,
      );

  static String? _getParsedGiftCode(ScanResult root) => root.parsedGiftCode;

  static ScanResult _setParsedGiftCode(ScanResult root, String? value) =>
      root.copyWith(parsedGiftCode: value);

  ZorphyLens<ScanResult, String?> get parsedSku =>
      const ZorphyLens<ScanResult, String?>(
        path: ScanResult.parsedSkuPointer,
        get: _getParsedSku,
        set: _setParsedSku,
      );

  static String? _getParsedSku(ScanResult root) => root.parsedSku;

  static ScanResult _setParsedSku(ScanResult root, String? value) =>
      root.copyWith(parsedSku: value);

  ZorphyLens<ScanResult, DateTime> get scannedAt =>
      const ZorphyLens<ScanResult, DateTime>(
        path: ScanResult.scannedAtPointer,
        get: _getScannedAt,
        set: _setScannedAt,
      );

  static DateTime _getScannedAt(ScanResult root) => root.scannedAt;

  static ScanResult _setScannedAt(ScanResult root, DateTime value) =>
      root.copyWith(scannedAt: value);
}

/// Typed field descriptors over [ScanResult] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ScanResultFields.all`.
abstract final class ScanResultFields {
  static const ZorphyField<ScanResult, String> scanResultId =
      ZorphyField<ScanResult, String>(
        name: 'scanResultId',
        jsonKey: 'scanResultId',
        pointer: ScanResult.scanResultIdPointer,
        get: _getScanResultId,
        set: _setScanResultId,
      );

  static const ZorphyField<ScanResult, String> kind =
      ZorphyField<ScanResult, String>(
        name: 'kind',
        jsonKey: 'kind',
        pointer: ScanResult.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static const ZorphyField<ScanResult, String> rawText =
      ZorphyField<ScanResult, String>(
        name: 'rawText',
        jsonKey: 'rawText',
        pointer: ScanResult.rawTextPointer,
        get: _getRawText,
        set: _setRawText,
      );

  static const ZorphyField<ScanResult, double> confidence =
      ZorphyField<ScanResult, double>(
        name: 'confidence',
        jsonKey: 'confidence',
        pointer: ScanResult.confidencePointer,
        get: _getConfidence,
        set: _setConfidence,
      );

  static const ZorphyField<ScanResult, int?> parsedTotalMinor =
      ZorphyField<ScanResult, int?>(
        name: 'parsedTotalMinor',
        jsonKey: 'parsedTotalMinor',
        pointer: ScanResult.parsedTotalMinorPointer,
        get: _getParsedTotalMinor,
        set: _setParsedTotalMinor,
      );

  static const ZorphyField<ScanResult, String?> parsedGiftCode =
      ZorphyField<ScanResult, String?>(
        name: 'parsedGiftCode',
        jsonKey: 'parsedGiftCode',
        pointer: ScanResult.parsedGiftCodePointer,
        get: _getParsedGiftCode,
        set: _setParsedGiftCode,
      );

  static const ZorphyField<ScanResult, String?> parsedSku =
      ZorphyField<ScanResult, String?>(
        name: 'parsedSku',
        jsonKey: 'parsedSku',
        pointer: ScanResult.parsedSkuPointer,
        get: _getParsedSku,
        set: _setParsedSku,
      );

  static const ZorphyField<ScanResult, DateTime> scannedAt =
      ZorphyField<ScanResult, DateTime>(
        name: 'scannedAt',
        jsonKey: 'scannedAt',
        pointer: ScanResult.scannedAtPointer,
        get: _getScannedAt,
        set: _setScannedAt,
      );

  static final List<ZorphyField<ScanResult, Object?>> all = List.unmodifiable([
    scanResultId.asObject,
    kind.asObject,
    rawText.asObject,
    confidence.asObject,
    parsedTotalMinor.asObject,
    parsedGiftCode.asObject,
    parsedSku.asObject,
    scannedAt.asObject,
  ]);

  static String _getScanResultId(ScanResult root) => root.scanResultId;

  static ScanResult _setScanResultId(ScanResult root, String value) =>
      root.copyWith(scanResultId: value);

  static String _getKind(ScanResult root) => root.kind;

  static ScanResult _setKind(ScanResult root, String value) =>
      root.copyWith(kind: value);

  static String _getRawText(ScanResult root) => root.rawText;

  static ScanResult _setRawText(ScanResult root, String value) =>
      root.copyWith(rawText: value);

  static double _getConfidence(ScanResult root) => root.confidence;

  static ScanResult _setConfidence(ScanResult root, double value) =>
      root.copyWith(confidence: value);

  static int? _getParsedTotalMinor(ScanResult root) => root.parsedTotalMinor;

  static ScanResult _setParsedTotalMinor(ScanResult root, int? value) =>
      root.copyWith(parsedTotalMinor: value);

  static String? _getParsedGiftCode(ScanResult root) => root.parsedGiftCode;

  static ScanResult _setParsedGiftCode(ScanResult root, String? value) =>
      root.copyWith(parsedGiftCode: value);

  static String? _getParsedSku(ScanResult root) => root.parsedSku;

  static ScanResult _setParsedSku(ScanResult root, String? value) =>
      root.copyWith(parsedSku: value);

  static DateTime _getScannedAt(ScanResult root) => root.scannedAt;

  static ScanResult _setScannedAt(ScanResult root, DateTime value) =>
      root.copyWith(scannedAt: value);
}

/// The reflection-free descriptor for [ScanResult] (issue #251).
final class _ScanResultDescriptor
    implements
        ZorphySingleKeyDescriptor<ScanResult>,
        ZorphyPatchWireDecodable<ScanResult>,
        ZorphyKeyMapDigestible<ScanResult>,
        ZorphySingleKeyDigestible<ScanResult> {
  const _ScanResultDescriptor._();

  String get typeName {
    return 'ScanResult';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ScanResult, Object?>> get principalKeyFields {
    return [
      Field<ScanResult, Object?>(
        'scanResultId',
        (entity) => entity.scanResultId,
        (entity, value) => entity.copyWith(scanResultId: value as String),
      ),
    ];
  }

  Field<ScanResult, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ScanResult entity) {
    return <String, Object?>{'scanResultId': entity.scanResultId};
  }

  ZorphyBoundaryResult<void> validateKey(ScanResult entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ScanResult',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ScanResult entity) {
    return _keySegment('scanResultId', entity.scanResultId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'scanResultId', 'expected String');
    }
    return _keySegment('scanResultId', key);
  }

  Object? keyComponent(ScanResult entity, String field) {
    switch (field) {
      case 'scanResultId':
        return entity.scanResultId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['scanResultId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ScanResult.scanResultIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ScanResult',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<ScanResult, Object?>> get fields {
    return [
      Field<ScanResult, Object?>(
        'scanResultId',
        (entity) => entity.scanResultId,
        (entity, value) => entity.copyWith(scanResultId: value as String),
      ),
      Field<ScanResult, Object?>(
        'kind',
        (entity) => entity.kind,
        (entity, value) => entity.copyWith(kind: value as String),
      ),
      Field<ScanResult, Object?>(
        'rawText',
        (entity) => entity.rawText,
        (entity, value) => entity.copyWith(rawText: value as String),
      ),
      Field<ScanResult, Object?>(
        'confidence',
        (entity) => entity.confidence,
        (entity, value) => entity.copyWith(confidence: value as double),
      ),
      Field<ScanResult, Object?>(
        'parsedTotalMinor',
        (entity) => entity.parsedTotalMinor,
        (entity, value) => entity.copyWith(parsedTotalMinor: value as int?),
      ),
      Field<ScanResult, Object?>(
        'parsedGiftCode',
        (entity) => entity.parsedGiftCode,
        (entity, value) => entity.copyWith(parsedGiftCode: value as String?),
      ),
      Field<ScanResult, Object?>(
        'parsedSku',
        (entity) => entity.parsedSku,
        (entity, value) => entity.copyWith(parsedSku: value as String?),
      ),
      Field<ScanResult, Object?>(
        'scannedAt',
        (entity) => entity.scannedAt,
        (entity, value) => entity.copyWith(scannedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ScanResult>> get indexes {
    return const <ZorphyIndex<ScanResult>>[];
  }

  ZorphyPatch<ScanResult> diff(ScanResult previous, ScanResult next) {
    return ScanResultPatch.diff(previous, next);
  }

  ScanResult applyPatch(ScanResult entity, ZorphyPatch<ScanResult> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ScanResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ScanResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ScanResult.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ScanResult>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ScanResultPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ScanResult>>>(
          (value) => BoundaryOk<ZorphyPatch<ScanResult>>(value),
          (error) => BoundaryErr<ZorphyPatch<ScanResult>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('scanResultId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(ScanResult entity) {
    return entity.scanResultId;
  }

  Field<ScanResult, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ScanResult> a,
    ZorphyPatch<ScanResult> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ScanResult> composePatches(
    ZorphyPatch<ScanResult> base,
    ZorphyPatch<ScanResult> next,
  ) {
    return base.compose(next);
  }
}
