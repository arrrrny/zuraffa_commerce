// dart format width=80
part of 'console_report.dart';

// ignore_for_file: type=lint
final class ConsoleReport
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ConsoleReport.fromTrusted({
    required this.reportId,
    required this.capturedAt,
    required List<String> orderLines,
    required List<String> flagEntries,
    required this.walDepth,
    required this.outboxDepth,
  }) : orderLines = List<String>.unmodifiable(orderLines),
       flagEntries = List<String>.unmodifiable(flagEntries);

  final String reportId;

  final DateTime capturedAt;

  final List<String> orderLines;

  final List<String> flagEntries;

  final int walDepth;

  final int outboxDepth;

  static const ConsoleReportLenses lenses = ConsoleReportLenses();

  static const ZorphySingleKeyDescriptor<ConsoleReport> descriptor =
      _ConsoleReportDescriptor._();

  static const String reportIdPointer = '/reportId';

  static const String capturedAtPointer = '/capturedAt';

  static const String orderLinesPointer = '/orderLines';

  static const String flagEntriesPointer = '/flagEntries';

  static const String walDepthPointer = '/walDepth';

  static const String outboxDepthPointer = '/outboxDepth';

  ConsoleReportCopyWith get copyWith => _ConsoleReportCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConsoleReport &&
        this.reportId == other.reportId &&
        this.capturedAt == other.capturedAt &&
        ZorphyCollections.equals(this.orderLines, other.orderLines) &&
        ZorphyCollections.equals(this.flagEntries, other.flagEntries) &&
        this.walDepth == other.walDepth &&
        this.outboxDepth == other.outboxDepth;
  }

  @override
  int get hashCode => Object.hashAll([
    reportId,
    capturedAt,
    ZorphyCollections.hash(orderLines),
    ZorphyCollections.hash(flagEntries),
    walDepth,
    outboxDepth,
  ]);

  @override
  String toString() =>
      'ConsoleReport(reportId: ${reportId}, capturedAt: ${capturedAt}, orderLines: ${orderLines}, flagEntries: ${flagEntries}, walDepth: ${walDepth}, outboxDepth: ${outboxDepth})';

  String get principalKey => reportId;

  static ZorphyBoundaryResult<ConsoleReport> fromWire(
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
      return BoundaryErr<ConsoleReport>(
        targetType: 'ConsoleReport',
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
          'reportId',
          'capturedAt',
          'orderLines',
          'flagEntries',
          'walDepth',
          'outboxDepth',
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
    final Object? raw_reportId = rawMap['reportId'];
    final String? _reportId = _boundaryAs<String>(
      raw_reportId,
      reportIdPointer,
      violations,
    );
    final Object? raw_capturedAt = rawMap['capturedAt'];
    final DateTime? _capturedAt = _boundaryDateTime(
      raw_capturedAt,
      capturedAtPointer,
      violations,
    );
    final Object? raw_orderLines = rawMap['orderLines'];
    List<String>? _orderLines;
    final list_orderLines = _boundaryList(
      raw_orderLines,
      orderLinesPointer,
      violations,
    );
    if (list_orderLines != null) {
      final decoded_orderLines = <String>[];
      for (var i = 0; i < list_orderLines.length; i++) {
        final path_orderLines = orderLinesPointer + '[$i]';
        final element_orderLines = _boundaryAs<String>(
          list_orderLines[i],
          path_orderLines,
          violations,
        );
        if (element_orderLines != null) {
          decoded_orderLines.add(element_orderLines);
        }
      }
      _orderLines = decoded_orderLines;
    }
    final Object? raw_flagEntries = rawMap['flagEntries'];
    List<String>? _flagEntries;
    final list_flagEntries = _boundaryList(
      raw_flagEntries,
      flagEntriesPointer,
      violations,
    );
    if (list_flagEntries != null) {
      final decoded_flagEntries = <String>[];
      for (var i = 0; i < list_flagEntries.length; i++) {
        final path_flagEntries = flagEntriesPointer + '[$i]';
        final element_flagEntries = _boundaryAs<String>(
          list_flagEntries[i],
          path_flagEntries,
          violations,
        );
        if (element_flagEntries != null) {
          decoded_flagEntries.add(element_flagEntries);
        }
      }
      _flagEntries = decoded_flagEntries;
    }
    final Object? raw_walDepth = rawMap['walDepth'];
    final int? _walDepth = _boundaryAs<int>(
      raw_walDepth,
      walDepthPointer,
      violations,
    );
    final Object? raw_outboxDepth = rawMap['outboxDepth'];
    final int? _outboxDepth = _boundaryAs<int>(
      raw_outboxDepth,
      outboxDepthPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ConsoleReport>(
        targetType: 'ConsoleReport',
        violations: violations,
      );
    }
    return BoundaryOk<ConsoleReport>(
      ConsoleReport.fromTrusted(
        reportId: _reportId!,
        capturedAt: _capturedAt!,
        orderLines: _orderLines!,
        flagEntries: _flagEntries!,
        walDepth: _walDepth!,
        outboxDepth: _outboxDepth!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ConsoleReport',
      );
    }
    final map = <String, Object?>{};
    map['reportId'] = this.reportId;
    map['capturedAt'] = this.capturedAt.toIso8601String();
    map['orderLines'] = this.orderLines;
    map['flagEntries'] = this.flagEntries;
    map['walDepth'] = this.walDepth;
    map['outboxDepth'] = this.outboxDepth;
    return map;
  }

  static ZorphyBoundaryResult<ConsoleReport> fromJson(
    Map<String, dynamic> json,
  ) {
    return ConsoleReport.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ConsoleReport].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ConsoleReport, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      reportIdPointer => ZorphyLens<ConsoleReport, Object?>(
        path: reportIdPointer,
        get: (root) => root.reportId,
        set: (root, value) => root.copyWith(reportId: value as String),
      ),
      capturedAtPointer => ZorphyLens<ConsoleReport, Object?>(
        path: capturedAtPointer,
        get: (root) => root.capturedAt,
        set: (root, value) => root.copyWith(capturedAt: value as DateTime),
      ),
      orderLinesPointer => ZorphyLens<ConsoleReport, Object?>(
        path: orderLinesPointer,
        get: (root) => root.orderLines,
        set: (root, value) => root.copyWith(orderLines: value as List<String>),
      ),
      flagEntriesPointer => ZorphyLens<ConsoleReport, Object?>(
        path: flagEntriesPointer,
        get: (root) => root.flagEntries,
        set: (root, value) => root.copyWith(flagEntries: value as List<String>),
      ),
      walDepthPointer => ZorphyLens<ConsoleReport, Object?>(
        path: walDepthPointer,
        get: (root) => root.walDepth,
        set: (root, value) => root.copyWith(walDepth: value as int),
      ),
      outboxDepthPointer => ZorphyLens<ConsoleReport, Object?>(
        path: outboxDepthPointer,
        get: (root) => root.outboxDepth,
        set: (root, value) => root.copyWith(outboxDepth: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class ConsoleReportCopyWith {
  ConsoleReport call({
    String? reportId,
    DateTime? capturedAt,
    List<String>? orderLines,
    List<String>? flagEntries,
    int? walDepth,
    int? outboxDepth,
  });
}

final class _ConsoleReportCopyWith implements ConsoleReportCopyWith {
  const _ConsoleReportCopyWith(this._value);

  final ConsoleReport _value;

  @override
  ConsoleReport call({
    Object? reportId,
    Object? capturedAt,
    Object? orderLines,
    Object? flagEntries,
    Object? walDepth,
    Object? outboxDepth,
  }) {
    _value;
    return ConsoleReport.fromTrusted(
      reportId: reportId == null ? _value.reportId : reportId as String,
      capturedAt: capturedAt == null
          ? _value.capturedAt
          : capturedAt as DateTime,
      orderLines: orderLines == null
          ? _value.orderLines
          : orderLines as List<String>,
      flagEntries: flagEntries == null
          ? _value.flagEntries
          : flagEntries as List<String>,
      walDepth: walDepth == null ? _value.walDepth : walDepth as int,
      outboxDepth: outboxDepth == null
          ? _value.outboxDepth
          : outboxDepth as int,
    );
  }
}

final class ConsoleReportPatch implements ZorphyPatch<ConsoleReport> {
  ConsoleReportPatch({
    PatchValue<String> reportId = const PatchValue.unchanged(),
    PatchValue<DateTime> capturedAt = const PatchValue.unchanged(),
    PatchValue<List<String>> orderLines = const PatchValue.unchanged(),
    PatchValue<List<String>> flagEntries = const PatchValue.unchanged(),
    PatchValue<int> walDepth = const PatchValue.unchanged(),
    PatchValue<int> outboxDepth = const PatchValue.unchanged(),
  }) : reportId = reportId,
       capturedAt = capturedAt,
       orderLines = orderLines,
       flagEntries = flagEntries,
       walDepth = walDepth,
       outboxDepth = outboxDepth;

  final PatchValue<String> reportId;

  final PatchValue<DateTime> capturedAt;

  final PatchValue<List<String>> orderLines;

  final PatchValue<List<String>> flagEntries;

  final PatchValue<int> walDepth;

  final PatchValue<int> outboxDepth;

  ConsoleReportPatch withReportId(String value) {
    return ConsoleReportPatch(
      reportId: PatchValue.set(value),
      capturedAt: this.capturedAt,
      orderLines: this.orderLines,
      flagEntries: this.flagEntries,
      walDepth: this.walDepth,
      outboxDepth: this.outboxDepth,
    );
  }

  ConsoleReportPatch withCapturedAt(DateTime value) {
    return ConsoleReportPatch(
      reportId: this.reportId,
      capturedAt: PatchValue.set(value),
      orderLines: this.orderLines,
      flagEntries: this.flagEntries,
      walDepth: this.walDepth,
      outboxDepth: this.outboxDepth,
    );
  }

  ConsoleReportPatch withOrderLines(List<String> value) {
    return ConsoleReportPatch(
      reportId: this.reportId,
      capturedAt: this.capturedAt,
      orderLines: PatchValue.set(value),
      flagEntries: this.flagEntries,
      walDepth: this.walDepth,
      outboxDepth: this.outboxDepth,
    );
  }

  ConsoleReportPatch withFlagEntries(List<String> value) {
    return ConsoleReportPatch(
      reportId: this.reportId,
      capturedAt: this.capturedAt,
      orderLines: this.orderLines,
      flagEntries: PatchValue.set(value),
      walDepth: this.walDepth,
      outboxDepth: this.outboxDepth,
    );
  }

  ConsoleReportPatch withWalDepth(int value) {
    return ConsoleReportPatch(
      reportId: this.reportId,
      capturedAt: this.capturedAt,
      orderLines: this.orderLines,
      flagEntries: this.flagEntries,
      walDepth: PatchValue.set(value),
      outboxDepth: this.outboxDepth,
    );
  }

  ConsoleReportPatch withOutboxDepth(int value) {
    return ConsoleReportPatch(
      reportId: this.reportId,
      capturedAt: this.capturedAt,
      orderLines: this.orderLines,
      flagEntries: this.flagEntries,
      walDepth: this.walDepth,
      outboxDepth: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return reportId.isUnchanged &&
        capturedAt.isUnchanged &&
        orderLines.isUnchanged &&
        flagEntries.isUnchanged &&
        walDepth.isUnchanged &&
        outboxDepth.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.reportId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ConsoleReport.reportIdPointer
            : '${ConsoleReport.reportIdPointer}$pointer',
      );
    }
    for (final pointer in this.capturedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ConsoleReport.capturedAtPointer
            : '${ConsoleReport.capturedAtPointer}$pointer',
      );
    }
    for (final pointer in this.orderLines.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ConsoleReport.orderLinesPointer
            : '${ConsoleReport.orderLinesPointer}$pointer',
      );
    }
    for (final pointer in this.flagEntries.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ConsoleReport.flagEntriesPointer
            : '${ConsoleReport.flagEntriesPointer}$pointer',
      );
    }
    for (final pointer in this.walDepth.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ConsoleReport.walDepthPointer
            : '${ConsoleReport.walDepthPointer}$pointer',
      );
    }
    for (final pointer in this.outboxDepth.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ConsoleReport.outboxDepthPointer
            : '${ConsoleReport.outboxDepthPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ConsoleReport apply(covariant ConsoleReport target) {
    if (isEmpty) return target;
    return target.copyWith(
      reportId: this.reportId.isUnchanged
          ? target.reportId
          : this.reportId.valueOrNull,
      capturedAt: this.capturedAt.isUnchanged
          ? target.capturedAt
          : this.capturedAt.valueOrNull,
      orderLines: this.orderLines.isUnchanged
          ? target.orderLines
          : this.orderLines.valueOrNull,
      flagEntries: this.flagEntries.isUnchanged
          ? target.flagEntries
          : this.flagEntries.valueOrNull,
      walDepth: this.walDepth.isUnchanged
          ? target.walDepth
          : this.walDepth.valueOrNull,
      outboxDepth: this.outboxDepth.isUnchanged
          ? target.outboxDepth
          : this.outboxDepth.valueOrNull,
    );
  }

  @override
  ConsoleReportPatch compose(ZorphyPatch<ConsoleReport> next) {
    if (next.isEmpty) return this;
    if (next is! ConsoleReportPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ConsoleReportPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ConsoleReportPatch(
      reportId: next.reportId.isUnchanged ? this.reportId : next.reportId,
      capturedAt: next.capturedAt.isUnchanged
          ? this.capturedAt
          : next.capturedAt,
      orderLines: next.orderLines.isUnchanged
          ? this.orderLines
          : next.orderLines,
      flagEntries: next.flagEntries.isUnchanged
          ? this.flagEntries
          : next.flagEntries,
      walDepth: next.walDepth.isUnchanged ? this.walDepth : next.walDepth,
      outboxDepth: next.outboxDepth.isUnchanged
          ? this.outboxDepth
          : next.outboxDepth,
    );
  }

  @override
  ConsoleReportPatch invert(ConsoleReport before) {
    return ConsoleReportPatch(
      reportId: this.reportId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.reportId),
      capturedAt: this.capturedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.capturedAt),
      orderLines: this.orderLines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.orderLines),
      flagEntries: this.flagEntries.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.flagEntries),
      walDepth: this.walDepth.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.walDepth),
      outboxDepth: this.outboxDepth.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.outboxDepth),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.reportId.isSet) wire['reportId'] = this.reportId.valueOrNull;
    if (this.capturedAt.isSet)
      wire['capturedAt'] = this.capturedAt.valueOrNull?.toIso8601String();
    if (this.orderLines.isSet)
      wire['orderLines'] = this.orderLines.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.flagEntries.isSet)
      wire['flagEntries'] = this.flagEntries.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.walDepth.isSet) wire['walDepth'] = this.walDepth.valueOrNull;
    if (this.outboxDepth.isSet)
      wire['outboxDepth'] = this.outboxDepth.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ConsoleReport',
      'patchKind': 'ConsoleReport',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ConsoleReportPatch diff(ConsoleReport previous, ConsoleReport next) {
    if (identical(previous, next)) return ConsoleReportPatch();
    final patch_reportId = previous.reportId != next.reportId
        ? PatchValue<String>.set(next.reportId)
        : const PatchValue<String>.unchanged();
    final patch_capturedAt = previous.capturedAt != next.capturedAt
        ? PatchValue<DateTime>.set(next.capturedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_orderLines =
        !zorphyCollectionEquals(previous.orderLines, next.orderLines)
        ? PatchValue<List<String>>.set(next.orderLines)
        : const PatchValue<List<String>>.unchanged();
    final patch_flagEntries =
        !zorphyCollectionEquals(previous.flagEntries, next.flagEntries)
        ? PatchValue<List<String>>.set(next.flagEntries)
        : const PatchValue<List<String>>.unchanged();
    final patch_walDepth = previous.walDepth != next.walDepth
        ? PatchValue<int>.set(next.walDepth)
        : const PatchValue<int>.unchanged();
    final patch_outboxDepth = previous.outboxDepth != next.outboxDepth
        ? PatchValue<int>.set(next.outboxDepth)
        : const PatchValue<int>.unchanged();
    return ConsoleReportPatch(
      reportId: patch_reportId,
      capturedAt: patch_capturedAt,
      orderLines: patch_orderLines,
      flagEntries: patch_flagEntries,
      walDepth: patch_walDepth,
      outboxDepth: patch_outboxDepth,
    );
  }

  static ZorphyBoundaryResult<ConsoleReportPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? reportIdValue;
    if (ops != null && ops.containsKey('reportId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['reportId'],
        '$prefix/reportId',
        violations,
      );
      reportIdValue = (() {
        final reportIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/reportId',
          violations,
        );
        return reportIdDecoded == null
            ? null
            : PatchValue<String>.set(reportIdDecoded);
      })();
    }
    PatchValue<DateTime>? capturedAtValue;
    if (ops != null && ops.containsKey('capturedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['capturedAt'],
        '$prefix/capturedAt',
        violations,
      );
      capturedAtValue = (() {
        final capturedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/capturedAt',
          violations,
        );
        return capturedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(capturedAtDecoded);
      })();
    }
    PatchValue<List<String>>? orderLinesValue;
    if (ops != null && ops.containsKey('orderLines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['orderLines'],
        '$prefix/orderLines',
        violations,
      );
      orderLinesValue = (() {
        final orderLinesDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/orderLines',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return orderLinesDecoded == null
            ? null
            : PatchValue<List<String>>.set(orderLinesDecoded);
      })();
    }
    PatchValue<List<String>>? flagEntriesValue;
    if (ops != null && ops.containsKey('flagEntries')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['flagEntries'],
        '$prefix/flagEntries',
        violations,
      );
      flagEntriesValue = (() {
        final flagEntriesDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/flagEntries',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return flagEntriesDecoded == null
            ? null
            : PatchValue<List<String>>.set(flagEntriesDecoded);
      })();
    }
    PatchValue<int>? walDepthValue;
    if (ops != null && ops.containsKey('walDepth')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['walDepth'],
        '$prefix/walDepth',
        violations,
      );
      walDepthValue = (() {
        final walDepthDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/walDepth',
          violations,
        );
        return walDepthDecoded == null
            ? null
            : PatchValue<int>.set(walDepthDecoded);
      })();
    }
    PatchValue<int>? outboxDepthValue;
    if (ops != null && ops.containsKey('outboxDepth')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['outboxDepth'],
        '$prefix/outboxDepth',
        violations,
      );
      outboxDepthValue = (() {
        final outboxDepthDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/outboxDepth',
          violations,
        );
        return outboxDepthDecoded == null
            ? null
            : PatchValue<int>.set(outboxDepthDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ConsoleReportPatch>(
        targetType: 'ConsoleReportPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ConsoleReportPatch>(
      ConsoleReportPatch(
        reportId: reportIdValue ?? const PatchValue<String>.unchanged(),
        capturedAt: capturedAtValue ?? const PatchValue<DateTime>.unchanged(),
        orderLines:
            orderLinesValue ?? const PatchValue<List<String>>.unchanged(),
        flagEntries:
            flagEntriesValue ?? const PatchValue<List<String>>.unchanged(),
        walDepth: walDepthValue ?? const PatchValue<int>.unchanged(),
        outboxDepth: outboxDepthValue ?? const PatchValue<int>.unchanged(),
      ),
    );
  }
}

class ConsoleReportMockData {
  ConsoleReportMockData._();

  static ConsoleReport single({int seed = 0, int depth = 0}) {
    return ConsoleReport.fromTrusted(
      reportId: 'reportid-${seed}',
      capturedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 817)),
      orderLines: ['orderlines-${seed}'],
      flagEntries: ['flagentries-${seed}'],
      walDepth: seed % 97 + 225,
      outboxDepth: seed % 97 + 814,
    );
  }

  static ConsoleReport? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ConsoleReport> list({int count = 10}) {
    return List<ConsoleReport>.generate(count, (index) => single(seed: index));
  }

  static ConsoleReportPatch samplePatch() {
    var patch = ConsoleReportPatch();
    patch = patch.withReportId('reportid-${0}');
    patch = patch.withCapturedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 817)),
    );
    patch = patch.withOrderLines(['orderlines-${0}']);
    patch = patch.withFlagEntries(['flagentries-${0}']);
    patch = patch.withWalDepth(0 % 97 + 225);
    patch = patch.withOutboxDepth(0 % 97 + 814);
    return patch;
  }
}

class ConsoleReportWireFixtures {
  ConsoleReportWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ConsoleReportMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('reportId'));
    maps.add(Map<String, Object?>.of(base)..['reportId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('capturedAt'));
    maps.add(Map<String, Object?>.of(base)..['capturedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('orderLines'));
    maps.add(Map<String, Object?>.of(base)..['orderLines'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('flagEntries'));
    maps.add(Map<String, Object?>.of(base)..['flagEntries'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('walDepth'));
    maps.add(Map<String, Object?>.of(base)..['walDepth'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('outboxDepth'));
    maps.add(Map<String, Object?>.of(base)..['outboxDepth'] = 'not-an-int');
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

/// Typed lenses over [ConsoleReport] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ConsoleReport.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ConsoleReportLenses {
  const ConsoleReportLenses();

  ZorphyLens<ConsoleReport, String> get reportId =>
      const ZorphyLens<ConsoleReport, String>(
        path: ConsoleReport.reportIdPointer,
        get: _getReportId,
        set: _setReportId,
      );

  static String _getReportId(ConsoleReport root) => root.reportId;

  static ConsoleReport _setReportId(ConsoleReport root, String value) =>
      root.copyWith(reportId: value);

  ZorphyLens<ConsoleReport, DateTime> get capturedAt =>
      const ZorphyLens<ConsoleReport, DateTime>(
        path: ConsoleReport.capturedAtPointer,
        get: _getCapturedAt,
        set: _setCapturedAt,
      );

  static DateTime _getCapturedAt(ConsoleReport root) => root.capturedAt;

  static ConsoleReport _setCapturedAt(ConsoleReport root, DateTime value) =>
      root.copyWith(capturedAt: value);

  ZorphyLens<ConsoleReport, List<String>> get orderLines =>
      const ZorphyLens<ConsoleReport, List<String>>(
        path: ConsoleReport.orderLinesPointer,
        get: _getOrderLines,
        set: _setOrderLines,
      );

  static List<String> _getOrderLines(ConsoleReport root) => root.orderLines;

  static ConsoleReport _setOrderLines(ConsoleReport root, List<String> value) =>
      root.copyWith(orderLines: value);

  ZorphyLens<ConsoleReport, List<String>> get flagEntries =>
      const ZorphyLens<ConsoleReport, List<String>>(
        path: ConsoleReport.flagEntriesPointer,
        get: _getFlagEntries,
        set: _setFlagEntries,
      );

  static List<String> _getFlagEntries(ConsoleReport root) => root.flagEntries;

  static ConsoleReport _setFlagEntries(
    ConsoleReport root,
    List<String> value,
  ) => root.copyWith(flagEntries: value);

  ZorphyLens<ConsoleReport, int> get walDepth =>
      const ZorphyLens<ConsoleReport, int>(
        path: ConsoleReport.walDepthPointer,
        get: _getWalDepth,
        set: _setWalDepth,
      );

  static int _getWalDepth(ConsoleReport root) => root.walDepth;

  static ConsoleReport _setWalDepth(ConsoleReport root, int value) =>
      root.copyWith(walDepth: value);

  ZorphyLens<ConsoleReport, int> get outboxDepth =>
      const ZorphyLens<ConsoleReport, int>(
        path: ConsoleReport.outboxDepthPointer,
        get: _getOutboxDepth,
        set: _setOutboxDepth,
      );

  static int _getOutboxDepth(ConsoleReport root) => root.outboxDepth;

  static ConsoleReport _setOutboxDepth(ConsoleReport root, int value) =>
      root.copyWith(outboxDepth: value);
}

/// Typed field descriptors over [ConsoleReport] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ConsoleReportFields.all`.
abstract final class ConsoleReportFields {
  static const ZorphyField<ConsoleReport, String> reportId =
      ZorphyField<ConsoleReport, String>(
        name: 'reportId',
        jsonKey: 'reportId',
        pointer: ConsoleReport.reportIdPointer,
        get: _getReportId,
        set: _setReportId,
      );

  static const ZorphyField<ConsoleReport, DateTime> capturedAt =
      ZorphyField<ConsoleReport, DateTime>(
        name: 'capturedAt',
        jsonKey: 'capturedAt',
        pointer: ConsoleReport.capturedAtPointer,
        get: _getCapturedAt,
        set: _setCapturedAt,
      );

  static const ZorphyField<ConsoleReport, List<String>> orderLines =
      ZorphyField<ConsoleReport, List<String>>(
        name: 'orderLines',
        jsonKey: 'orderLines',
        pointer: ConsoleReport.orderLinesPointer,
        get: _getOrderLines,
        set: _setOrderLines,
      );

  static const ZorphyField<ConsoleReport, List<String>> flagEntries =
      ZorphyField<ConsoleReport, List<String>>(
        name: 'flagEntries',
        jsonKey: 'flagEntries',
        pointer: ConsoleReport.flagEntriesPointer,
        get: _getFlagEntries,
        set: _setFlagEntries,
      );

  static const ZorphyField<ConsoleReport, int> walDepth =
      ZorphyField<ConsoleReport, int>(
        name: 'walDepth',
        jsonKey: 'walDepth',
        pointer: ConsoleReport.walDepthPointer,
        get: _getWalDepth,
        set: _setWalDepth,
      );

  static const ZorphyField<ConsoleReport, int> outboxDepth =
      ZorphyField<ConsoleReport, int>(
        name: 'outboxDepth',
        jsonKey: 'outboxDepth',
        pointer: ConsoleReport.outboxDepthPointer,
        get: _getOutboxDepth,
        set: _setOutboxDepth,
      );

  static final List<ZorphyField<ConsoleReport, Object?>> all =
      List.unmodifiable([
        reportId.asObject,
        capturedAt.asObject,
        orderLines.asObject,
        flagEntries.asObject,
        walDepth.asObject,
        outboxDepth.asObject,
      ]);

  static String _getReportId(ConsoleReport root) => root.reportId;

  static ConsoleReport _setReportId(ConsoleReport root, String value) =>
      root.copyWith(reportId: value);

  static DateTime _getCapturedAt(ConsoleReport root) => root.capturedAt;

  static ConsoleReport _setCapturedAt(ConsoleReport root, DateTime value) =>
      root.copyWith(capturedAt: value);

  static List<String> _getOrderLines(ConsoleReport root) => root.orderLines;

  static ConsoleReport _setOrderLines(ConsoleReport root, List<String> value) =>
      root.copyWith(orderLines: value);

  static List<String> _getFlagEntries(ConsoleReport root) => root.flagEntries;

  static ConsoleReport _setFlagEntries(
    ConsoleReport root,
    List<String> value,
  ) => root.copyWith(flagEntries: value);

  static int _getWalDepth(ConsoleReport root) => root.walDepth;

  static ConsoleReport _setWalDepth(ConsoleReport root, int value) =>
      root.copyWith(walDepth: value);

  static int _getOutboxDepth(ConsoleReport root) => root.outboxDepth;

  static ConsoleReport _setOutboxDepth(ConsoleReport root, int value) =>
      root.copyWith(outboxDepth: value);
}

/// The reflection-free descriptor for [ConsoleReport] (issue #251).
final class _ConsoleReportDescriptor
    implements
        ZorphySingleKeyDescriptor<ConsoleReport>,
        ZorphyPatchWireDecodable<ConsoleReport>,
        ZorphyKeyMapDigestible<ConsoleReport>,
        ZorphySingleKeyDigestible<ConsoleReport> {
  const _ConsoleReportDescriptor._();

  String get typeName {
    return 'ConsoleReport';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ConsoleReport, Object?>> get principalKeyFields {
    return [
      Field<ConsoleReport, Object?>(
        'reportId',
        (entity) => entity.reportId,
        (entity, value) => entity.copyWith(reportId: value as String),
      ),
    ];
  }

  Field<ConsoleReport, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ConsoleReport entity) {
    return <String, Object?>{'reportId': entity.reportId};
  }

  ZorphyBoundaryResult<void> validateKey(ConsoleReport entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ConsoleReport',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ConsoleReport entity) {
    return _keySegment('reportId', entity.reportId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'reportId', 'expected String');
    }
    return _keySegment('reportId', key);
  }

  Object? keyComponent(ConsoleReport entity, String field) {
    switch (field) {
      case 'reportId':
        return entity.reportId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['reportId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ConsoleReport.reportIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ConsoleReport',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<ConsoleReport, Object?>> get fields {
    return [
      Field<ConsoleReport, Object?>(
        'reportId',
        (entity) => entity.reportId,
        (entity, value) => entity.copyWith(reportId: value as String),
      ),
      Field<ConsoleReport, Object?>(
        'capturedAt',
        (entity) => entity.capturedAt,
        (entity, value) => entity.copyWith(capturedAt: value as DateTime),
      ),
      Field<ConsoleReport, Object?>(
        'orderLines',
        (entity) => entity.orderLines,
        (entity, value) => entity.copyWith(orderLines: value as List<String>),
      ),
      Field<ConsoleReport, Object?>(
        'flagEntries',
        (entity) => entity.flagEntries,
        (entity, value) => entity.copyWith(flagEntries: value as List<String>),
      ),
      Field<ConsoleReport, Object?>(
        'walDepth',
        (entity) => entity.walDepth,
        (entity, value) => entity.copyWith(walDepth: value as int),
      ),
      Field<ConsoleReport, Object?>(
        'outboxDepth',
        (entity) => entity.outboxDepth,
        (entity, value) => entity.copyWith(outboxDepth: value as int),
      ),
    ];
  }

  List<ZorphyIndex<ConsoleReport>> get indexes {
    return const <ZorphyIndex<ConsoleReport>>[];
  }

  ZorphyPatch<ConsoleReport> diff(ConsoleReport previous, ConsoleReport next) {
    return ConsoleReportPatch.diff(previous, next);
  }

  ConsoleReport applyPatch(
    ConsoleReport entity,
    ZorphyPatch<ConsoleReport> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ConsoleReport entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ConsoleReport> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ConsoleReport.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ConsoleReport>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ConsoleReportPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ConsoleReport>>>(
          (value) => BoundaryOk<ZorphyPatch<ConsoleReport>>(value),
          (error) => BoundaryErr<ZorphyPatch<ConsoleReport>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('reportId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(ConsoleReport entity) {
    return entity.reportId;
  }

  Field<ConsoleReport, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ConsoleReport> a,
    ZorphyPatch<ConsoleReport> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ConsoleReport> composePatches(
    ZorphyPatch<ConsoleReport> base,
    ZorphyPatch<ConsoleReport> next,
  ) {
    return base.compose(next);
  }
}
