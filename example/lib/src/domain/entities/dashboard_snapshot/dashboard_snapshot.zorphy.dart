// dart format width=80
part of 'dashboard_snapshot.dart';

// ignore_for_file: type=lint
final class DashboardSnapshot
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  DashboardSnapshot.fromTrusted({
    required this.snapshotId,
    required this.capturedAt,
    required List<String> featureFlags,
    required this.appVersionGate,
    required this.circuitBreakerState,
    required this.connectivity,
    required this.walPending,
    required this.outboxPending,
  }) : featureFlags = List<String>.unmodifiable(featureFlags);

  final String snapshotId;

  final DateTime capturedAt;

  final List<String> featureFlags;

  final String appVersionGate;

  final String circuitBreakerState;

  final String connectivity;

  final int walPending;

  final int outboxPending;

  static const DashboardSnapshotLenses lenses = DashboardSnapshotLenses();

  static const ZorphySingleKeyDescriptor<DashboardSnapshot> descriptor =
      _DashboardSnapshotDescriptor._();

  static const String snapshotIdPointer = '/snapshotId';

  static const String capturedAtPointer = '/capturedAt';

  static const String featureFlagsPointer = '/featureFlags';

  static const String appVersionGatePointer = '/appVersionGate';

  static const String circuitBreakerStatePointer = '/circuitBreakerState';

  static const String connectivityPointer = '/connectivity';

  static const String walPendingPointer = '/walPending';

  static const String outboxPendingPointer = '/outboxPending';

  DashboardSnapshotCopyWith get copyWith => _DashboardSnapshotCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DashboardSnapshot &&
        this.snapshotId == other.snapshotId &&
        this.capturedAt == other.capturedAt &&
        ZorphyCollections.equals(this.featureFlags, other.featureFlags) &&
        this.appVersionGate == other.appVersionGate &&
        this.circuitBreakerState == other.circuitBreakerState &&
        this.connectivity == other.connectivity &&
        this.walPending == other.walPending &&
        this.outboxPending == other.outboxPending;
  }

  @override
  int get hashCode => Object.hashAll([
    snapshotId,
    capturedAt,
    ZorphyCollections.hash(featureFlags),
    appVersionGate,
    circuitBreakerState,
    connectivity,
    walPending,
    outboxPending,
  ]);

  @override
  String toString() =>
      'DashboardSnapshot(snapshotId: ${snapshotId}, capturedAt: ${capturedAt}, featureFlags: ${featureFlags}, appVersionGate: ${appVersionGate}, circuitBreakerState: ${circuitBreakerState}, connectivity: ${connectivity}, walPending: ${walPending}, outboxPending: ${outboxPending})';

  String get principalKey => snapshotId;

  static ZorphyBoundaryResult<DashboardSnapshot> fromWire(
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
      return BoundaryErr<DashboardSnapshot>(
        targetType: 'DashboardSnapshot',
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
          'snapshotId',
          'capturedAt',
          'featureFlags',
          'appVersionGate',
          'circuitBreakerState',
          'connectivity',
          'walPending',
          'outboxPending',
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
    final Object? raw_snapshotId = rawMap['snapshotId'];
    final String? _snapshotId = _boundaryAs<String>(
      raw_snapshotId,
      snapshotIdPointer,
      violations,
    );
    final Object? raw_capturedAt = rawMap['capturedAt'];
    final DateTime? _capturedAt = _boundaryDateTime(
      raw_capturedAt,
      capturedAtPointer,
      violations,
    );
    final Object? raw_featureFlags = rawMap['featureFlags'];
    List<String>? _featureFlags;
    final list_featureFlags = _boundaryList(
      raw_featureFlags,
      featureFlagsPointer,
      violations,
    );
    if (list_featureFlags != null) {
      final decoded_featureFlags = <String>[];
      for (var i = 0; i < list_featureFlags.length; i++) {
        final path_featureFlags = featureFlagsPointer + '[$i]';
        final element_featureFlags = _boundaryAs<String>(
          list_featureFlags[i],
          path_featureFlags,
          violations,
        );
        if (element_featureFlags != null) {
          decoded_featureFlags.add(element_featureFlags);
        }
      }
      _featureFlags = decoded_featureFlags;
    }
    final Object? raw_appVersionGate = rawMap['appVersionGate'];
    final String? _appVersionGate = _boundaryAs<String>(
      raw_appVersionGate,
      appVersionGatePointer,
      violations,
    );
    final Object? raw_circuitBreakerState = rawMap['circuitBreakerState'];
    final String? _circuitBreakerState = _boundaryAs<String>(
      raw_circuitBreakerState,
      circuitBreakerStatePointer,
      violations,
    );
    final Object? raw_connectivity = rawMap['connectivity'];
    final String? _connectivity = _boundaryAs<String>(
      raw_connectivity,
      connectivityPointer,
      violations,
    );
    final Object? raw_walPending = rawMap['walPending'];
    final int? _walPending = _boundaryAs<int>(
      raw_walPending,
      walPendingPointer,
      violations,
    );
    final Object? raw_outboxPending = rawMap['outboxPending'];
    final int? _outboxPending = _boundaryAs<int>(
      raw_outboxPending,
      outboxPendingPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<DashboardSnapshot>(
        targetType: 'DashboardSnapshot',
        violations: violations,
      );
    }
    return BoundaryOk<DashboardSnapshot>(
      DashboardSnapshot.fromTrusted(
        snapshotId: _snapshotId!,
        capturedAt: _capturedAt!,
        featureFlags: _featureFlags!,
        appVersionGate: _appVersionGate!,
        circuitBreakerState: _circuitBreakerState!,
        connectivity: _connectivity!,
        walPending: _walPending!,
        outboxPending: _outboxPending!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DashboardSnapshot',
      );
    }
    final map = <String, Object?>{};
    map['snapshotId'] = this.snapshotId;
    map['capturedAt'] = this.capturedAt.toIso8601String();
    map['featureFlags'] = this.featureFlags;
    map['appVersionGate'] = this.appVersionGate;
    map['circuitBreakerState'] = this.circuitBreakerState;
    map['connectivity'] = this.connectivity;
    map['walPending'] = this.walPending;
    map['outboxPending'] = this.outboxPending;
    return map;
  }

  static ZorphyBoundaryResult<DashboardSnapshot> fromJson(
    Map<String, dynamic> json,
  ) {
    return DashboardSnapshot.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DashboardSnapshot].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DashboardSnapshot, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      snapshotIdPointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: snapshotIdPointer,
        get: (root) => root.snapshotId,
        set: (root, value) => root.copyWith(snapshotId: value as String),
      ),
      capturedAtPointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: capturedAtPointer,
        get: (root) => root.capturedAt,
        set: (root, value) => root.copyWith(capturedAt: value as DateTime),
      ),
      featureFlagsPointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: featureFlagsPointer,
        get: (root) => root.featureFlags,
        set: (root, value) =>
            root.copyWith(featureFlags: value as List<String>),
      ),
      appVersionGatePointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: appVersionGatePointer,
        get: (root) => root.appVersionGate,
        set: (root, value) => root.copyWith(appVersionGate: value as String),
      ),
      circuitBreakerStatePointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: circuitBreakerStatePointer,
        get: (root) => root.circuitBreakerState,
        set: (root, value) =>
            root.copyWith(circuitBreakerState: value as String),
      ),
      connectivityPointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: connectivityPointer,
        get: (root) => root.connectivity,
        set: (root, value) => root.copyWith(connectivity: value as String),
      ),
      walPendingPointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: walPendingPointer,
        get: (root) => root.walPending,
        set: (root, value) => root.copyWith(walPending: value as int),
      ),
      outboxPendingPointer => ZorphyLens<DashboardSnapshot, Object?>(
        path: outboxPendingPointer,
        get: (root) => root.outboxPending,
        set: (root, value) => root.copyWith(outboxPending: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class DashboardSnapshotCopyWith {
  DashboardSnapshot call({
    String? snapshotId,
    DateTime? capturedAt,
    List<String>? featureFlags,
    String? appVersionGate,
    String? circuitBreakerState,
    String? connectivity,
    int? walPending,
    int? outboxPending,
  });
}

final class _DashboardSnapshotCopyWith implements DashboardSnapshotCopyWith {
  const _DashboardSnapshotCopyWith(this._value);

  final DashboardSnapshot _value;

  @override
  DashboardSnapshot call({
    Object? snapshotId,
    Object? capturedAt,
    Object? featureFlags,
    Object? appVersionGate,
    Object? circuitBreakerState,
    Object? connectivity,
    Object? walPending,
    Object? outboxPending,
  }) {
    _value;
    return DashboardSnapshot.fromTrusted(
      snapshotId: snapshotId == null ? _value.snapshotId : snapshotId as String,
      capturedAt: capturedAt == null
          ? _value.capturedAt
          : capturedAt as DateTime,
      featureFlags: featureFlags == null
          ? _value.featureFlags
          : featureFlags as List<String>,
      appVersionGate: appVersionGate == null
          ? _value.appVersionGate
          : appVersionGate as String,
      circuitBreakerState: circuitBreakerState == null
          ? _value.circuitBreakerState
          : circuitBreakerState as String,
      connectivity: connectivity == null
          ? _value.connectivity
          : connectivity as String,
      walPending: walPending == null ? _value.walPending : walPending as int,
      outboxPending: outboxPending == null
          ? _value.outboxPending
          : outboxPending as int,
    );
  }
}

final class DashboardSnapshotPatch implements ZorphyPatch<DashboardSnapshot> {
  DashboardSnapshotPatch({
    PatchValue<String> snapshotId = const PatchValue.unchanged(),
    PatchValue<DateTime> capturedAt = const PatchValue.unchanged(),
    PatchValue<List<String>> featureFlags = const PatchValue.unchanged(),
    PatchValue<String> appVersionGate = const PatchValue.unchanged(),
    PatchValue<String> circuitBreakerState = const PatchValue.unchanged(),
    PatchValue<String> connectivity = const PatchValue.unchanged(),
    PatchValue<int> walPending = const PatchValue.unchanged(),
    PatchValue<int> outboxPending = const PatchValue.unchanged(),
  }) : snapshotId = snapshotId,
       capturedAt = capturedAt,
       featureFlags = featureFlags,
       appVersionGate = appVersionGate,
       circuitBreakerState = circuitBreakerState,
       connectivity = connectivity,
       walPending = walPending,
       outboxPending = outboxPending;

  final PatchValue<String> snapshotId;

  final PatchValue<DateTime> capturedAt;

  final PatchValue<List<String>> featureFlags;

  final PatchValue<String> appVersionGate;

  final PatchValue<String> circuitBreakerState;

  final PatchValue<String> connectivity;

  final PatchValue<int> walPending;

  final PatchValue<int> outboxPending;

  DashboardSnapshotPatch withSnapshotId(String value) {
    return DashboardSnapshotPatch(
      snapshotId: PatchValue.set(value),
      capturedAt: this.capturedAt,
      featureFlags: this.featureFlags,
      appVersionGate: this.appVersionGate,
      circuitBreakerState: this.circuitBreakerState,
      connectivity: this.connectivity,
      walPending: this.walPending,
      outboxPending: this.outboxPending,
    );
  }

  DashboardSnapshotPatch withCapturedAt(DateTime value) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId,
      capturedAt: PatchValue.set(value),
      featureFlags: this.featureFlags,
      appVersionGate: this.appVersionGate,
      circuitBreakerState: this.circuitBreakerState,
      connectivity: this.connectivity,
      walPending: this.walPending,
      outboxPending: this.outboxPending,
    );
  }

  DashboardSnapshotPatch withFeatureFlags(List<String> value) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId,
      capturedAt: this.capturedAt,
      featureFlags: PatchValue.set(value),
      appVersionGate: this.appVersionGate,
      circuitBreakerState: this.circuitBreakerState,
      connectivity: this.connectivity,
      walPending: this.walPending,
      outboxPending: this.outboxPending,
    );
  }

  DashboardSnapshotPatch withAppVersionGate(String value) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId,
      capturedAt: this.capturedAt,
      featureFlags: this.featureFlags,
      appVersionGate: PatchValue.set(value),
      circuitBreakerState: this.circuitBreakerState,
      connectivity: this.connectivity,
      walPending: this.walPending,
      outboxPending: this.outboxPending,
    );
  }

  DashboardSnapshotPatch withCircuitBreakerState(String value) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId,
      capturedAt: this.capturedAt,
      featureFlags: this.featureFlags,
      appVersionGate: this.appVersionGate,
      circuitBreakerState: PatchValue.set(value),
      connectivity: this.connectivity,
      walPending: this.walPending,
      outboxPending: this.outboxPending,
    );
  }

  DashboardSnapshotPatch withConnectivity(String value) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId,
      capturedAt: this.capturedAt,
      featureFlags: this.featureFlags,
      appVersionGate: this.appVersionGate,
      circuitBreakerState: this.circuitBreakerState,
      connectivity: PatchValue.set(value),
      walPending: this.walPending,
      outboxPending: this.outboxPending,
    );
  }

  DashboardSnapshotPatch withWalPending(int value) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId,
      capturedAt: this.capturedAt,
      featureFlags: this.featureFlags,
      appVersionGate: this.appVersionGate,
      circuitBreakerState: this.circuitBreakerState,
      connectivity: this.connectivity,
      walPending: PatchValue.set(value),
      outboxPending: this.outboxPending,
    );
  }

  DashboardSnapshotPatch withOutboxPending(int value) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId,
      capturedAt: this.capturedAt,
      featureFlags: this.featureFlags,
      appVersionGate: this.appVersionGate,
      circuitBreakerState: this.circuitBreakerState,
      connectivity: this.connectivity,
      walPending: this.walPending,
      outboxPending: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return snapshotId.isUnchanged &&
        capturedAt.isUnchanged &&
        featureFlags.isUnchanged &&
        appVersionGate.isUnchanged &&
        circuitBreakerState.isUnchanged &&
        connectivity.isUnchanged &&
        walPending.isUnchanged &&
        outboxPending.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.snapshotId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.snapshotIdPointer
            : '${DashboardSnapshot.snapshotIdPointer}$pointer',
      );
    }
    for (final pointer in this.capturedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.capturedAtPointer
            : '${DashboardSnapshot.capturedAtPointer}$pointer',
      );
    }
    for (final pointer in this.featureFlags.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.featureFlagsPointer
            : '${DashboardSnapshot.featureFlagsPointer}$pointer',
      );
    }
    for (final pointer in this.appVersionGate.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.appVersionGatePointer
            : '${DashboardSnapshot.appVersionGatePointer}$pointer',
      );
    }
    for (final pointer in this.circuitBreakerState.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.circuitBreakerStatePointer
            : '${DashboardSnapshot.circuitBreakerStatePointer}$pointer',
      );
    }
    for (final pointer in this.connectivity.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.connectivityPointer
            : '${DashboardSnapshot.connectivityPointer}$pointer',
      );
    }
    for (final pointer in this.walPending.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.walPendingPointer
            : '${DashboardSnapshot.walPendingPointer}$pointer',
      );
    }
    for (final pointer in this.outboxPending.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? DashboardSnapshot.outboxPendingPointer
            : '${DashboardSnapshot.outboxPendingPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  DashboardSnapshot apply(covariant DashboardSnapshot target) {
    if (isEmpty) return target;
    return target.copyWith(
      snapshotId: this.snapshotId.isUnchanged
          ? target.snapshotId
          : this.snapshotId.valueOrNull,
      capturedAt: this.capturedAt.isUnchanged
          ? target.capturedAt
          : this.capturedAt.valueOrNull,
      featureFlags: this.featureFlags.isUnchanged
          ? target.featureFlags
          : this.featureFlags.valueOrNull,
      appVersionGate: this.appVersionGate.isUnchanged
          ? target.appVersionGate
          : this.appVersionGate.valueOrNull,
      circuitBreakerState: this.circuitBreakerState.isUnchanged
          ? target.circuitBreakerState
          : this.circuitBreakerState.valueOrNull,
      connectivity: this.connectivity.isUnchanged
          ? target.connectivity
          : this.connectivity.valueOrNull,
      walPending: this.walPending.isUnchanged
          ? target.walPending
          : this.walPending.valueOrNull,
      outboxPending: this.outboxPending.isUnchanged
          ? target.outboxPending
          : this.outboxPending.valueOrNull,
    );
  }

  @override
  DashboardSnapshotPatch compose(ZorphyPatch<DashboardSnapshot> next) {
    if (next.isEmpty) return this;
    if (next is! DashboardSnapshotPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'DashboardSnapshotPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return DashboardSnapshotPatch(
      snapshotId: next.snapshotId.isUnchanged
          ? this.snapshotId
          : next.snapshotId,
      capturedAt: next.capturedAt.isUnchanged
          ? this.capturedAt
          : next.capturedAt,
      featureFlags: next.featureFlags.isUnchanged
          ? this.featureFlags
          : next.featureFlags,
      appVersionGate: next.appVersionGate.isUnchanged
          ? this.appVersionGate
          : next.appVersionGate,
      circuitBreakerState: next.circuitBreakerState.isUnchanged
          ? this.circuitBreakerState
          : next.circuitBreakerState,
      connectivity: next.connectivity.isUnchanged
          ? this.connectivity
          : next.connectivity,
      walPending: next.walPending.isUnchanged
          ? this.walPending
          : next.walPending,
      outboxPending: next.outboxPending.isUnchanged
          ? this.outboxPending
          : next.outboxPending,
    );
  }

  @override
  DashboardSnapshotPatch invert(DashboardSnapshot before) {
    return DashboardSnapshotPatch(
      snapshotId: this.snapshotId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.snapshotId),
      capturedAt: this.capturedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.capturedAt),
      featureFlags: this.featureFlags.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.featureFlags),
      appVersionGate: this.appVersionGate.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.appVersionGate),
      circuitBreakerState: this.circuitBreakerState.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.circuitBreakerState),
      connectivity: this.connectivity.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.connectivity),
      walPending: this.walPending.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.walPending),
      outboxPending: this.outboxPending.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.outboxPending),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.snapshotId.isSet) wire['snapshotId'] = this.snapshotId.valueOrNull;
    if (this.capturedAt.isSet)
      wire['capturedAt'] = this.capturedAt.valueOrNull?.toIso8601String();
    if (this.featureFlags.isSet)
      wire['featureFlags'] = this.featureFlags.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.appVersionGate.isSet)
      wire['appVersionGate'] = this.appVersionGate.valueOrNull;
    if (this.circuitBreakerState.isSet)
      wire['circuitBreakerState'] = this.circuitBreakerState.valueOrNull;
    if (this.connectivity.isSet)
      wire['connectivity'] = this.connectivity.valueOrNull;
    if (this.walPending.isSet) wire['walPending'] = this.walPending.valueOrNull;
    if (this.outboxPending.isSet)
      wire['outboxPending'] = this.outboxPending.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'DashboardSnapshot',
      'patchKind': 'DashboardSnapshot',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static DashboardSnapshotPatch diff(
    DashboardSnapshot previous,
    DashboardSnapshot next,
  ) {
    if (identical(previous, next)) return DashboardSnapshotPatch();
    final patch_snapshotId = previous.snapshotId != next.snapshotId
        ? PatchValue<String>.set(next.snapshotId)
        : const PatchValue<String>.unchanged();
    final patch_capturedAt = previous.capturedAt != next.capturedAt
        ? PatchValue<DateTime>.set(next.capturedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_featureFlags =
        !zorphyCollectionEquals(previous.featureFlags, next.featureFlags)
        ? PatchValue<List<String>>.set(next.featureFlags)
        : const PatchValue<List<String>>.unchanged();
    final patch_appVersionGate = previous.appVersionGate != next.appVersionGate
        ? PatchValue<String>.set(next.appVersionGate)
        : const PatchValue<String>.unchanged();
    final patch_circuitBreakerState =
        previous.circuitBreakerState != next.circuitBreakerState
        ? PatchValue<String>.set(next.circuitBreakerState)
        : const PatchValue<String>.unchanged();
    final patch_connectivity = previous.connectivity != next.connectivity
        ? PatchValue<String>.set(next.connectivity)
        : const PatchValue<String>.unchanged();
    final patch_walPending = previous.walPending != next.walPending
        ? PatchValue<int>.set(next.walPending)
        : const PatchValue<int>.unchanged();
    final patch_outboxPending = previous.outboxPending != next.outboxPending
        ? PatchValue<int>.set(next.outboxPending)
        : const PatchValue<int>.unchanged();
    return DashboardSnapshotPatch(
      snapshotId: patch_snapshotId,
      capturedAt: patch_capturedAt,
      featureFlags: patch_featureFlags,
      appVersionGate: patch_appVersionGate,
      circuitBreakerState: patch_circuitBreakerState,
      connectivity: patch_connectivity,
      walPending: patch_walPending,
      outboxPending: patch_outboxPending,
    );
  }

  static ZorphyBoundaryResult<DashboardSnapshotPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? snapshotIdValue;
    if (ops != null && ops.containsKey('snapshotId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['snapshotId'],
        '$prefix/snapshotId',
        violations,
      );
      snapshotIdValue = (() {
        final snapshotIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/snapshotId',
          violations,
        );
        return snapshotIdDecoded == null
            ? null
            : PatchValue<String>.set(snapshotIdDecoded);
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
    PatchValue<List<String>>? featureFlagsValue;
    if (ops != null && ops.containsKey('featureFlags')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['featureFlags'],
        '$prefix/featureFlags',
        violations,
      );
      featureFlagsValue = (() {
        final featureFlagsDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/featureFlags',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return featureFlagsDecoded == null
            ? null
            : PatchValue<List<String>>.set(featureFlagsDecoded);
      })();
    }
    PatchValue<String>? appVersionGateValue;
    if (ops != null && ops.containsKey('appVersionGate')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['appVersionGate'],
        '$prefix/appVersionGate',
        violations,
      );
      appVersionGateValue = (() {
        final appVersionGateDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/appVersionGate',
          violations,
        );
        return appVersionGateDecoded == null
            ? null
            : PatchValue<String>.set(appVersionGateDecoded);
      })();
    }
    PatchValue<String>? circuitBreakerStateValue;
    if (ops != null && ops.containsKey('circuitBreakerState')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['circuitBreakerState'],
        '$prefix/circuitBreakerState',
        violations,
      );
      circuitBreakerStateValue = (() {
        final circuitBreakerStateDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/circuitBreakerState',
          violations,
        );
        return circuitBreakerStateDecoded == null
            ? null
            : PatchValue<String>.set(circuitBreakerStateDecoded);
      })();
    }
    PatchValue<String>? connectivityValue;
    if (ops != null && ops.containsKey('connectivity')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['connectivity'],
        '$prefix/connectivity',
        violations,
      );
      connectivityValue = (() {
        final connectivityDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/connectivity',
          violations,
        );
        return connectivityDecoded == null
            ? null
            : PatchValue<String>.set(connectivityDecoded);
      })();
    }
    PatchValue<int>? walPendingValue;
    if (ops != null && ops.containsKey('walPending')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['walPending'],
        '$prefix/walPending',
        violations,
      );
      walPendingValue = (() {
        final walPendingDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/walPending',
          violations,
        );
        return walPendingDecoded == null
            ? null
            : PatchValue<int>.set(walPendingDecoded);
      })();
    }
    PatchValue<int>? outboxPendingValue;
    if (ops != null && ops.containsKey('outboxPending')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['outboxPending'],
        '$prefix/outboxPending',
        violations,
      );
      outboxPendingValue = (() {
        final outboxPendingDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/outboxPending',
          violations,
        );
        return outboxPendingDecoded == null
            ? null
            : PatchValue<int>.set(outboxPendingDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DashboardSnapshotPatch>(
        targetType: 'DashboardSnapshotPatch',
        violations: violations,
      );
    }
    return BoundaryOk<DashboardSnapshotPatch>(
      DashboardSnapshotPatch(
        snapshotId: snapshotIdValue ?? const PatchValue<String>.unchanged(),
        capturedAt: capturedAtValue ?? const PatchValue<DateTime>.unchanged(),
        featureFlags:
            featureFlagsValue ?? const PatchValue<List<String>>.unchanged(),
        appVersionGate:
            appVersionGateValue ?? const PatchValue<String>.unchanged(),
        circuitBreakerState:
            circuitBreakerStateValue ?? const PatchValue<String>.unchanged(),
        connectivity: connectivityValue ?? const PatchValue<String>.unchanged(),
        walPending: walPendingValue ?? const PatchValue<int>.unchanged(),
        outboxPending: outboxPendingValue ?? const PatchValue<int>.unchanged(),
      ),
    );
  }
}

class DashboardSnapshotMockData {
  DashboardSnapshotMockData._();

  static DashboardSnapshot single({int seed = 0, int depth = 0}) {
    return DashboardSnapshot.fromTrusted(
      snapshotId: 'snapshotid-${seed}',
      capturedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 817)),
      featureFlags: ['featureflags-${seed}'],
      appVersionGate: 'appversiongate-${seed}',
      circuitBreakerState: 'circuitbreakerstate-${seed}',
      connectivity: 'connectivity-${seed}',
      walPending: seed % 97 + 173,
      outboxPending: seed % 97 + 202,
    );
  }

  static DashboardSnapshot? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DashboardSnapshot> list({int count = 10}) {
    return List<DashboardSnapshot>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static DashboardSnapshotPatch samplePatch() {
    var patch = DashboardSnapshotPatch();
    patch = patch.withSnapshotId('snapshotid-${0}');
    patch = patch.withCapturedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 817)),
    );
    patch = patch.withFeatureFlags(['featureflags-${0}']);
    patch = patch.withAppVersionGate('appversiongate-${0}');
    patch = patch.withCircuitBreakerState('circuitbreakerstate-${0}');
    patch = patch.withConnectivity('connectivity-${0}');
    patch = patch.withWalPending(0 % 97 + 173);
    patch = patch.withOutboxPending(0 % 97 + 202);
    return patch;
  }
}

class DashboardSnapshotWireFixtures {
  DashboardSnapshotWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DashboardSnapshotMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('snapshotId'));
    maps.add(Map<String, Object?>.of(base)..['snapshotId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('capturedAt'));
    maps.add(Map<String, Object?>.of(base)..['capturedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('featureFlags'));
    maps.add(Map<String, Object?>.of(base)..['featureFlags'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('appVersionGate'));
    maps.add(Map<String, Object?>.of(base)..['appVersionGate'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('circuitBreakerState'));
    maps.add(Map<String, Object?>.of(base)..['circuitBreakerState'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('connectivity'));
    maps.add(Map<String, Object?>.of(base)..['connectivity'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('walPending'));
    maps.add(Map<String, Object?>.of(base)..['walPending'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('outboxPending'));
    maps.add(Map<String, Object?>.of(base)..['outboxPending'] = 'not-an-int');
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

/// Typed lenses over [DashboardSnapshot] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DashboardSnapshot.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DashboardSnapshotLenses {
  const DashboardSnapshotLenses();

  ZorphyLens<DashboardSnapshot, String> get snapshotId =>
      const ZorphyLens<DashboardSnapshot, String>(
        path: DashboardSnapshot.snapshotIdPointer,
        get: _getSnapshotId,
        set: _setSnapshotId,
      );

  static String _getSnapshotId(DashboardSnapshot root) => root.snapshotId;

  static DashboardSnapshot _setSnapshotId(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(snapshotId: value);

  ZorphyLens<DashboardSnapshot, DateTime> get capturedAt =>
      const ZorphyLens<DashboardSnapshot, DateTime>(
        path: DashboardSnapshot.capturedAtPointer,
        get: _getCapturedAt,
        set: _setCapturedAt,
      );

  static DateTime _getCapturedAt(DashboardSnapshot root) => root.capturedAt;

  static DashboardSnapshot _setCapturedAt(
    DashboardSnapshot root,
    DateTime value,
  ) => root.copyWith(capturedAt: value);

  ZorphyLens<DashboardSnapshot, List<String>> get featureFlags =>
      const ZorphyLens<DashboardSnapshot, List<String>>(
        path: DashboardSnapshot.featureFlagsPointer,
        get: _getFeatureFlags,
        set: _setFeatureFlags,
      );

  static List<String> _getFeatureFlags(DashboardSnapshot root) =>
      root.featureFlags;

  static DashboardSnapshot _setFeatureFlags(
    DashboardSnapshot root,
    List<String> value,
  ) => root.copyWith(featureFlags: value);

  ZorphyLens<DashboardSnapshot, String> get appVersionGate =>
      const ZorphyLens<DashboardSnapshot, String>(
        path: DashboardSnapshot.appVersionGatePointer,
        get: _getAppVersionGate,
        set: _setAppVersionGate,
      );

  static String _getAppVersionGate(DashboardSnapshot root) =>
      root.appVersionGate;

  static DashboardSnapshot _setAppVersionGate(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(appVersionGate: value);

  ZorphyLens<DashboardSnapshot, String> get circuitBreakerState =>
      const ZorphyLens<DashboardSnapshot, String>(
        path: DashboardSnapshot.circuitBreakerStatePointer,
        get: _getCircuitBreakerState,
        set: _setCircuitBreakerState,
      );

  static String _getCircuitBreakerState(DashboardSnapshot root) =>
      root.circuitBreakerState;

  static DashboardSnapshot _setCircuitBreakerState(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(circuitBreakerState: value);

  ZorphyLens<DashboardSnapshot, String> get connectivity =>
      const ZorphyLens<DashboardSnapshot, String>(
        path: DashboardSnapshot.connectivityPointer,
        get: _getConnectivity,
        set: _setConnectivity,
      );

  static String _getConnectivity(DashboardSnapshot root) => root.connectivity;

  static DashboardSnapshot _setConnectivity(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(connectivity: value);

  ZorphyLens<DashboardSnapshot, int> get walPending =>
      const ZorphyLens<DashboardSnapshot, int>(
        path: DashboardSnapshot.walPendingPointer,
        get: _getWalPending,
        set: _setWalPending,
      );

  static int _getWalPending(DashboardSnapshot root) => root.walPending;

  static DashboardSnapshot _setWalPending(DashboardSnapshot root, int value) =>
      root.copyWith(walPending: value);

  ZorphyLens<DashboardSnapshot, int> get outboxPending =>
      const ZorphyLens<DashboardSnapshot, int>(
        path: DashboardSnapshot.outboxPendingPointer,
        get: _getOutboxPending,
        set: _setOutboxPending,
      );

  static int _getOutboxPending(DashboardSnapshot root) => root.outboxPending;

  static DashboardSnapshot _setOutboxPending(
    DashboardSnapshot root,
    int value,
  ) => root.copyWith(outboxPending: value);
}

/// Typed field descriptors over [DashboardSnapshot] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DashboardSnapshotFields.all`.
abstract final class DashboardSnapshotFields {
  static const ZorphyField<DashboardSnapshot, String> snapshotId =
      ZorphyField<DashboardSnapshot, String>(
        name: 'snapshotId',
        jsonKey: 'snapshotId',
        pointer: DashboardSnapshot.snapshotIdPointer,
        get: _getSnapshotId,
        set: _setSnapshotId,
      );

  static const ZorphyField<DashboardSnapshot, DateTime> capturedAt =
      ZorphyField<DashboardSnapshot, DateTime>(
        name: 'capturedAt',
        jsonKey: 'capturedAt',
        pointer: DashboardSnapshot.capturedAtPointer,
        get: _getCapturedAt,
        set: _setCapturedAt,
      );

  static const ZorphyField<DashboardSnapshot, List<String>> featureFlags =
      ZorphyField<DashboardSnapshot, List<String>>(
        name: 'featureFlags',
        jsonKey: 'featureFlags',
        pointer: DashboardSnapshot.featureFlagsPointer,
        get: _getFeatureFlags,
        set: _setFeatureFlags,
      );

  static const ZorphyField<DashboardSnapshot, String> appVersionGate =
      ZorphyField<DashboardSnapshot, String>(
        name: 'appVersionGate',
        jsonKey: 'appVersionGate',
        pointer: DashboardSnapshot.appVersionGatePointer,
        get: _getAppVersionGate,
        set: _setAppVersionGate,
      );

  static const ZorphyField<DashboardSnapshot, String> circuitBreakerState =
      ZorphyField<DashboardSnapshot, String>(
        name: 'circuitBreakerState',
        jsonKey: 'circuitBreakerState',
        pointer: DashboardSnapshot.circuitBreakerStatePointer,
        get: _getCircuitBreakerState,
        set: _setCircuitBreakerState,
      );

  static const ZorphyField<DashboardSnapshot, String> connectivity =
      ZorphyField<DashboardSnapshot, String>(
        name: 'connectivity',
        jsonKey: 'connectivity',
        pointer: DashboardSnapshot.connectivityPointer,
        get: _getConnectivity,
        set: _setConnectivity,
      );

  static const ZorphyField<DashboardSnapshot, int> walPending =
      ZorphyField<DashboardSnapshot, int>(
        name: 'walPending',
        jsonKey: 'walPending',
        pointer: DashboardSnapshot.walPendingPointer,
        get: _getWalPending,
        set: _setWalPending,
      );

  static const ZorphyField<DashboardSnapshot, int> outboxPending =
      ZorphyField<DashboardSnapshot, int>(
        name: 'outboxPending',
        jsonKey: 'outboxPending',
        pointer: DashboardSnapshot.outboxPendingPointer,
        get: _getOutboxPending,
        set: _setOutboxPending,
      );

  static final List<ZorphyField<DashboardSnapshot, Object?>> all =
      List.unmodifiable([
        snapshotId.asObject,
        capturedAt.asObject,
        featureFlags.asObject,
        appVersionGate.asObject,
        circuitBreakerState.asObject,
        connectivity.asObject,
        walPending.asObject,
        outboxPending.asObject,
      ]);

  static String _getSnapshotId(DashboardSnapshot root) => root.snapshotId;

  static DashboardSnapshot _setSnapshotId(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(snapshotId: value);

  static DateTime _getCapturedAt(DashboardSnapshot root) => root.capturedAt;

  static DashboardSnapshot _setCapturedAt(
    DashboardSnapshot root,
    DateTime value,
  ) => root.copyWith(capturedAt: value);

  static List<String> _getFeatureFlags(DashboardSnapshot root) =>
      root.featureFlags;

  static DashboardSnapshot _setFeatureFlags(
    DashboardSnapshot root,
    List<String> value,
  ) => root.copyWith(featureFlags: value);

  static String _getAppVersionGate(DashboardSnapshot root) =>
      root.appVersionGate;

  static DashboardSnapshot _setAppVersionGate(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(appVersionGate: value);

  static String _getCircuitBreakerState(DashboardSnapshot root) =>
      root.circuitBreakerState;

  static DashboardSnapshot _setCircuitBreakerState(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(circuitBreakerState: value);

  static String _getConnectivity(DashboardSnapshot root) => root.connectivity;

  static DashboardSnapshot _setConnectivity(
    DashboardSnapshot root,
    String value,
  ) => root.copyWith(connectivity: value);

  static int _getWalPending(DashboardSnapshot root) => root.walPending;

  static DashboardSnapshot _setWalPending(DashboardSnapshot root, int value) =>
      root.copyWith(walPending: value);

  static int _getOutboxPending(DashboardSnapshot root) => root.outboxPending;

  static DashboardSnapshot _setOutboxPending(
    DashboardSnapshot root,
    int value,
  ) => root.copyWith(outboxPending: value);
}

/// The reflection-free descriptor for [DashboardSnapshot] (issue #251).
final class _DashboardSnapshotDescriptor
    implements
        ZorphySingleKeyDescriptor<DashboardSnapshot>,
        ZorphyPatchWireDecodable<DashboardSnapshot>,
        ZorphyKeyMapDigestible<DashboardSnapshot>,
        ZorphySingleKeyDigestible<DashboardSnapshot> {
  const _DashboardSnapshotDescriptor._();

  String get typeName {
    return 'DashboardSnapshot';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<DashboardSnapshot, Object?>> get principalKeyFields {
    return [
      Field<DashboardSnapshot, Object?>(
        'snapshotId',
        (entity) => entity.snapshotId,
        (entity, value) => entity.copyWith(snapshotId: value as String),
      ),
    ];
  }

  Field<DashboardSnapshot, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(DashboardSnapshot entity) {
    return <String, Object?>{'snapshotId': entity.snapshotId};
  }

  ZorphyBoundaryResult<void> validateKey(DashboardSnapshot entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'DashboardSnapshot',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(DashboardSnapshot entity) {
    return _keySegment('snapshotId', entity.snapshotId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'snapshotId', 'expected String');
    }
    return _keySegment('snapshotId', key);
  }

  Object? keyComponent(DashboardSnapshot entity, String field) {
    switch (field) {
      case 'snapshotId':
        return entity.snapshotId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['snapshotId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: DashboardSnapshot.snapshotIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'DashboardSnapshot',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<DashboardSnapshot, Object?>> get fields {
    return [
      Field<DashboardSnapshot, Object?>(
        'snapshotId',
        (entity) => entity.snapshotId,
        (entity, value) => entity.copyWith(snapshotId: value as String),
      ),
      Field<DashboardSnapshot, Object?>(
        'capturedAt',
        (entity) => entity.capturedAt,
        (entity, value) => entity.copyWith(capturedAt: value as DateTime),
      ),
      Field<DashboardSnapshot, Object?>(
        'featureFlags',
        (entity) => entity.featureFlags,
        (entity, value) => entity.copyWith(featureFlags: value as List<String>),
      ),
      Field<DashboardSnapshot, Object?>(
        'appVersionGate',
        (entity) => entity.appVersionGate,
        (entity, value) => entity.copyWith(appVersionGate: value as String),
      ),
      Field<DashboardSnapshot, Object?>(
        'circuitBreakerState',
        (entity) => entity.circuitBreakerState,
        (entity, value) =>
            entity.copyWith(circuitBreakerState: value as String),
      ),
      Field<DashboardSnapshot, Object?>(
        'connectivity',
        (entity) => entity.connectivity,
        (entity, value) => entity.copyWith(connectivity: value as String),
      ),
      Field<DashboardSnapshot, Object?>(
        'walPending',
        (entity) => entity.walPending,
        (entity, value) => entity.copyWith(walPending: value as int),
      ),
      Field<DashboardSnapshot, Object?>(
        'outboxPending',
        (entity) => entity.outboxPending,
        (entity, value) => entity.copyWith(outboxPending: value as int),
      ),
    ];
  }

  List<ZorphyIndex<DashboardSnapshot>> get indexes {
    return const <ZorphyIndex<DashboardSnapshot>>[];
  }

  ZorphyPatch<DashboardSnapshot> diff(
    DashboardSnapshot previous,
    DashboardSnapshot next,
  ) {
    return DashboardSnapshotPatch.diff(previous, next);
  }

  DashboardSnapshot applyPatch(
    DashboardSnapshot entity,
    ZorphyPatch<DashboardSnapshot> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(DashboardSnapshot entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DashboardSnapshot> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DashboardSnapshot.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<DashboardSnapshot>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return DashboardSnapshotPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<DashboardSnapshot>>>(
          (value) => BoundaryOk<ZorphyPatch<DashboardSnapshot>>(value),
          (error) => BoundaryErr<ZorphyPatch<DashboardSnapshot>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('snapshotId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(DashboardSnapshot entity) {
    return entity.snapshotId;
  }

  Field<DashboardSnapshot, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<DashboardSnapshot> a,
    ZorphyPatch<DashboardSnapshot> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<DashboardSnapshot> composePatches(
    ZorphyPatch<DashboardSnapshot> base,
    ZorphyPatch<DashboardSnapshot> next,
  ) {
    return base.compose(next);
  }
}
