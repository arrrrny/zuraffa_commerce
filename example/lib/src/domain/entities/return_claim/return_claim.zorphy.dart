// dart format width=80
part of 'return_claim.dart';

// ignore_for_file: type=lint
typedef ReturnClaimKey = ({String orderId, String claimId});

final class ReturnClaim
    implements ZorphyEntityBase<ReturnClaimKey>, ZorphyBoundedWireEncodable {
  const ReturnClaim.fromTrusted({
    required this.orderId,
    required this.claimId,
    required this.reason,
    required this.status,
  });

  final String orderId;

  final String claimId;

  final String reason;

  final String status;

  static const ReturnClaimLenses lenses = ReturnClaimLenses();

  static const ZorphyCompositeKeyDescriptor<ReturnClaim, ReturnClaimKey>
  descriptor = _ReturnClaimDescriptor._();

  static const String orderIdPointer = '/orderId';

  static const String claimIdPointer = '/claimId';

  static const String reasonPointer = '/reason';

  static const String statusPointer = '/status';

  ReturnClaimCopyWith get copyWith => _ReturnClaimCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReturnClaim &&
        this.orderId == other.orderId &&
        this.claimId == other.claimId &&
        this.reason == other.reason &&
        this.status == other.status;
  }

  @override
  int get hashCode => Object.hashAll([orderId, claimId, reason, status]);

  @override
  String toString() =>
      'ReturnClaim(orderId: ${orderId}, claimId: ${claimId}, reason: ${reason}, status: ${status})';

  ReturnClaimKey get principalKey => (orderId: orderId, claimId: claimId);

  static ZorphyBoundaryResult<ReturnClaim> fromWire(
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
      return BoundaryErr<ReturnClaim>(
        targetType: 'ReturnClaim',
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
        if (!<String>{'orderId', 'claimId', 'reason', 'status'}.contains(key)) {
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
    final Object? raw_orderId = rawMap['orderId'];
    final String? _orderId = _boundaryAs<String>(
      raw_orderId,
      orderIdPointer,
      violations,
    );
    final Object? raw_claimId = rawMap['claimId'];
    final String? _claimId = _boundaryAs<String>(
      raw_claimId,
      claimIdPointer,
      violations,
    );
    final Object? raw_reason = rawMap['reason'];
    final String? _reason = _boundaryAs<String>(
      raw_reason,
      reasonPointer,
      violations,
    );
    final Object? raw_status = rawMap['status'];
    final String? _status = _boundaryAs<String>(
      raw_status,
      statusPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ReturnClaim>(
        targetType: 'ReturnClaim',
        violations: violations,
      );
    }
    return BoundaryOk<ReturnClaim>(
      ReturnClaim.fromTrusted(
        orderId: _orderId!,
        claimId: _claimId!,
        reason: _reason!,
        status: _status!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ReturnClaim',
      );
    }
    final map = <String, Object?>{};
    map['orderId'] = this.orderId;
    map['claimId'] = this.claimId;
    map['reason'] = this.reason;
    map['status'] = this.status;
    return map;
  }

  static ZorphyBoundaryResult<ReturnClaim> fromJson(Map<String, dynamic> json) {
    return ReturnClaim.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ReturnClaim].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ReturnClaim, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      orderIdPointer => ZorphyLens<ReturnClaim, Object?>(
        path: orderIdPointer,
        get: (root) => root.orderId,
        set: (root, value) => root.copyWith(orderId: value as String),
      ),
      claimIdPointer => ZorphyLens<ReturnClaim, Object?>(
        path: claimIdPointer,
        get: (root) => root.claimId,
        set: (root, value) => root.copyWith(claimId: value as String),
      ),
      reasonPointer => ZorphyLens<ReturnClaim, Object?>(
        path: reasonPointer,
        get: (root) => root.reason,
        set: (root, value) => root.copyWith(reason: value as String),
      ),
      statusPointer => ZorphyLens<ReturnClaim, Object?>(
        path: statusPointer,
        get: (root) => root.status,
        set: (root, value) => root.copyWith(status: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ReturnClaimCopyWith {
  ReturnClaim call({
    String? orderId,
    String? claimId,
    String? reason,
    String? status,
  });
}

final class _ReturnClaimCopyWith implements ReturnClaimCopyWith {
  const _ReturnClaimCopyWith(this._value);

  final ReturnClaim _value;

  @override
  ReturnClaim call({
    Object? orderId,
    Object? claimId,
    Object? reason,
    Object? status,
  }) {
    _value;
    return ReturnClaim.fromTrusted(
      orderId: orderId == null ? _value.orderId : orderId as String,
      claimId: claimId == null ? _value.claimId : claimId as String,
      reason: reason == null ? _value.reason : reason as String,
      status: status == null ? _value.status : status as String,
    );
  }
}

final class ReturnClaimPatch implements ZorphyPatch<ReturnClaim> {
  ReturnClaimPatch({
    PatchValue<String> orderId = const PatchValue.unchanged(),
    PatchValue<String> claimId = const PatchValue.unchanged(),
    PatchValue<String> reason = const PatchValue.unchanged(),
    PatchValue<String> status = const PatchValue.unchanged(),
  }) : orderId = orderId,
       claimId = claimId,
       reason = reason,
       status = status;

  final PatchValue<String> orderId;

  final PatchValue<String> claimId;

  final PatchValue<String> reason;

  final PatchValue<String> status;

  ReturnClaimPatch withOrderId(String value) {
    return ReturnClaimPatch(
      orderId: PatchValue.set(value),
      claimId: this.claimId,
      reason: this.reason,
      status: this.status,
    );
  }

  ReturnClaimPatch withClaimId(String value) {
    return ReturnClaimPatch(
      orderId: this.orderId,
      claimId: PatchValue.set(value),
      reason: this.reason,
      status: this.status,
    );
  }

  ReturnClaimPatch withReason(String value) {
    return ReturnClaimPatch(
      orderId: this.orderId,
      claimId: this.claimId,
      reason: PatchValue.set(value),
      status: this.status,
    );
  }

  ReturnClaimPatch withStatus(String value) {
    return ReturnClaimPatch(
      orderId: this.orderId,
      claimId: this.claimId,
      reason: this.reason,
      status: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return orderId.isUnchanged &&
        claimId.isUnchanged &&
        reason.isUnchanged &&
        status.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.orderId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ReturnClaim.orderIdPointer
            : '${ReturnClaim.orderIdPointer}$pointer',
      );
    }
    for (final pointer in this.claimId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ReturnClaim.claimIdPointer
            : '${ReturnClaim.claimIdPointer}$pointer',
      );
    }
    for (final pointer in this.reason.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ReturnClaim.reasonPointer
            : '${ReturnClaim.reasonPointer}$pointer',
      );
    }
    for (final pointer in this.status.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ReturnClaim.statusPointer
            : '${ReturnClaim.statusPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ReturnClaim apply(covariant ReturnClaim target) {
    if (isEmpty) return target;
    return target.copyWith(
      orderId: this.orderId.isUnchanged
          ? target.orderId
          : this.orderId.valueOrNull,
      claimId: this.claimId.isUnchanged
          ? target.claimId
          : this.claimId.valueOrNull,
      reason: this.reason.isUnchanged ? target.reason : this.reason.valueOrNull,
      status: this.status.isUnchanged ? target.status : this.status.valueOrNull,
    );
  }

  @override
  ReturnClaimPatch compose(ZorphyPatch<ReturnClaim> next) {
    if (next.isEmpty) return this;
    if (next is! ReturnClaimPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ReturnClaimPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ReturnClaimPatch(
      orderId: next.orderId.isUnchanged ? this.orderId : next.orderId,
      claimId: next.claimId.isUnchanged ? this.claimId : next.claimId,
      reason: next.reason.isUnchanged ? this.reason : next.reason,
      status: next.status.isUnchanged ? this.status : next.status,
    );
  }

  @override
  ReturnClaimPatch invert(ReturnClaim before) {
    return ReturnClaimPatch(
      orderId: this.orderId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.orderId),
      claimId: this.claimId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.claimId),
      reason: this.reason.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.reason),
      status: this.status.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.status),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.orderId.isSet) wire['orderId'] = this.orderId.valueOrNull;
    if (this.claimId.isSet) wire['claimId'] = this.claimId.valueOrNull;
    if (this.reason.isSet) wire['reason'] = this.reason.valueOrNull;
    if (this.status.isSet) wire['status'] = this.status.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ReturnClaim',
      'patchKind': 'ReturnClaim',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ReturnClaimPatch diff(ReturnClaim previous, ReturnClaim next) {
    if (identical(previous, next)) return ReturnClaimPatch();
    final patch_orderId = previous.orderId != next.orderId
        ? PatchValue<String>.set(next.orderId)
        : const PatchValue<String>.unchanged();
    final patch_claimId = previous.claimId != next.claimId
        ? PatchValue<String>.set(next.claimId)
        : const PatchValue<String>.unchanged();
    final patch_reason = previous.reason != next.reason
        ? PatchValue<String>.set(next.reason)
        : const PatchValue<String>.unchanged();
    final patch_status = previous.status != next.status
        ? PatchValue<String>.set(next.status)
        : const PatchValue<String>.unchanged();
    return ReturnClaimPatch(
      orderId: patch_orderId,
      claimId: patch_claimId,
      reason: patch_reason,
      status: patch_status,
    );
  }

  static ZorphyBoundaryResult<ReturnClaimPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? orderIdValue;
    if (ops != null && ops.containsKey('orderId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['orderId'],
        '$prefix/orderId',
        violations,
      );
      orderIdValue = (() {
        final orderIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/orderId',
          violations,
        );
        return orderIdDecoded == null
            ? null
            : PatchValue<String>.set(orderIdDecoded);
      })();
    }
    PatchValue<String>? claimIdValue;
    if (ops != null && ops.containsKey('claimId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['claimId'],
        '$prefix/claimId',
        violations,
      );
      claimIdValue = (() {
        final claimIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/claimId',
          violations,
        );
        return claimIdDecoded == null
            ? null
            : PatchValue<String>.set(claimIdDecoded);
      })();
    }
    PatchValue<String>? reasonValue;
    if (ops != null && ops.containsKey('reason')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['reason'],
        '$prefix/reason',
        violations,
      );
      reasonValue = (() {
        final reasonDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/reason',
          violations,
        );
        return reasonDecoded == null
            ? null
            : PatchValue<String>.set(reasonDecoded);
      })();
    }
    PatchValue<String>? statusValue;
    if (ops != null && ops.containsKey('status')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['status'],
        '$prefix/status',
        violations,
      );
      statusValue = (() {
        final statusDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/status',
          violations,
        );
        return statusDecoded == null
            ? null
            : PatchValue<String>.set(statusDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ReturnClaimPatch>(
        targetType: 'ReturnClaimPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ReturnClaimPatch>(
      ReturnClaimPatch(
        orderId: orderIdValue ?? const PatchValue<String>.unchanged(),
        claimId: claimIdValue ?? const PatchValue<String>.unchanged(),
        reason: reasonValue ?? const PatchValue<String>.unchanged(),
        status: statusValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class ReturnClaimMockData {
  ReturnClaimMockData._();

  static ReturnClaim single({
    int seed = 0,
    int depth = 0,
    ReturnClaimKey? key,
  }) {
    return ReturnClaim.fromTrusted(
      orderId: key != null ? key.orderId : 'orderid-${seed}',
      claimId: key != null ? key.claimId : 'claimid-${seed}',
      reason: 'reason-${seed}',
      status: 'status-${seed}',
    );
  }

  static ReturnClaim? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ReturnClaim> list({int count = 10}) {
    return List<ReturnClaim>.generate(count, (index) => single(seed: index));
  }

  static ReturnClaimPatch samplePatch() {
    var patch = ReturnClaimPatch();
    patch = patch.withOrderId('orderid-${0}');
    patch = patch.withClaimId('claimid-${0}');
    patch = patch.withReason('reason-${0}');
    patch = patch.withStatus('status-${0}');
    return patch;
  }
}

class ReturnClaimWireFixtures {
  ReturnClaimWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ReturnClaimMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderId'));
    maps.add(Map<String, Object?>.of(base)..['orderId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('claimId'));
    maps.add(Map<String, Object?>.of(base)..['claimId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('reason'));
    maps.add(Map<String, Object?>.of(base)..['reason'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('status'));
    maps.add(Map<String, Object?>.of(base)..['status'] = 12345);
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

/// Typed lenses over [ReturnClaim] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ReturnClaim.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ReturnClaimLenses {
  const ReturnClaimLenses();

  ZorphyLens<ReturnClaim, String> get orderId =>
      const ZorphyLens<ReturnClaim, String>(
        path: ReturnClaim.orderIdPointer,
        get: _getOrderId,
        set: _setOrderId,
      );

  static String _getOrderId(ReturnClaim root) => root.orderId;

  static ReturnClaim _setOrderId(ReturnClaim root, String value) =>
      root.copyWith(orderId: value);

  ZorphyLens<ReturnClaim, String> get claimId =>
      const ZorphyLens<ReturnClaim, String>(
        path: ReturnClaim.claimIdPointer,
        get: _getClaimId,
        set: _setClaimId,
      );

  static String _getClaimId(ReturnClaim root) => root.claimId;

  static ReturnClaim _setClaimId(ReturnClaim root, String value) =>
      root.copyWith(claimId: value);

  ZorphyLens<ReturnClaim, String> get reason =>
      const ZorphyLens<ReturnClaim, String>(
        path: ReturnClaim.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static String _getReason(ReturnClaim root) => root.reason;

  static ReturnClaim _setReason(ReturnClaim root, String value) =>
      root.copyWith(reason: value);

  ZorphyLens<ReturnClaim, String> get status =>
      const ZorphyLens<ReturnClaim, String>(
        path: ReturnClaim.statusPointer,
        get: _getStatus,
        set: _setStatus,
      );

  static String _getStatus(ReturnClaim root) => root.status;

  static ReturnClaim _setStatus(ReturnClaim root, String value) =>
      root.copyWith(status: value);
}

/// Typed field descriptors over [ReturnClaim] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ReturnClaimFields.all`.
abstract final class ReturnClaimFields {
  static const ZorphyField<ReturnClaim, String> orderId =
      ZorphyField<ReturnClaim, String>(
        name: 'orderId',
        jsonKey: 'orderId',
        pointer: ReturnClaim.orderIdPointer,
        get: _getOrderId,
        set: _setOrderId,
      );

  static const ZorphyField<ReturnClaim, String> claimId =
      ZorphyField<ReturnClaim, String>(
        name: 'claimId',
        jsonKey: 'claimId',
        pointer: ReturnClaim.claimIdPointer,
        get: _getClaimId,
        set: _setClaimId,
      );

  static const ZorphyField<ReturnClaim, String> reason =
      ZorphyField<ReturnClaim, String>(
        name: 'reason',
        jsonKey: 'reason',
        pointer: ReturnClaim.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static const ZorphyField<ReturnClaim, String> status =
      ZorphyField<ReturnClaim, String>(
        name: 'status',
        jsonKey: 'status',
        pointer: ReturnClaim.statusPointer,
        get: _getStatus,
        set: _setStatus,
      );

  static final List<ZorphyField<ReturnClaim, Object?>> all = List.unmodifiable([
    orderId.asObject,
    claimId.asObject,
    reason.asObject,
    status.asObject,
  ]);

  static const ReturnClaimKeyField key = ReturnClaimKeyField();

  static String _getOrderId(ReturnClaim root) => root.orderId;

  static ReturnClaim _setOrderId(ReturnClaim root, String value) =>
      root.copyWith(orderId: value);

  static String _getClaimId(ReturnClaim root) => root.claimId;

  static ReturnClaim _setClaimId(ReturnClaim root, String value) =>
      root.copyWith(claimId: value);

  static String _getReason(ReturnClaim root) => root.reason;

  static ReturnClaim _setReason(ReturnClaim root, String value) =>
      root.copyWith(reason: value);

  static String _getStatus(ReturnClaim root) => root.status;

  static ReturnClaim _setStatus(ReturnClaim root, String value) =>
      root.copyWith(status: value);
}

/// The composite principal-key field of [ReturnClaim]
/// (zorphy#997).
final class ReturnClaimKeyField {
  const ReturnClaimKeyField();

  ZorphyFilter<ReturnClaim> equals({
    required String orderId,
    required String claimId,
  }) {
    return ZorphyAnd<ReturnClaim>(<ZorphyFilter<ReturnClaim>>[
      ReturnClaimFields.orderId.equals(orderId),
      ReturnClaimFields.claimId.equals(claimId),
    ]);
  }

  ZorphyFilter<ReturnClaim> isIn(Iterable<ReturnClaimKey> keys) {
    return ZorphyOr<ReturnClaim>([
      for (final key in keys)
        equals(orderId: key.orderId, claimId: key.claimId),
    ]);
  }

  ZorphyKeySort<ReturnClaim> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<ReturnClaim>(
      components: [
        ReturnClaimFields.orderId.asObject,
        ReturnClaimFields.claimId.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<ReturnClaim> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<ReturnClaim>(
      components: [
        ReturnClaimFields.orderId.asObject,
        ReturnClaimFields.claimId.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [ReturnClaim] (issue #251).
final class _ReturnClaimDescriptor
    implements
        ZorphyCompositeKeyDescriptor<ReturnClaim, ReturnClaimKey>,
        ZorphyPatchWireDecodable<ReturnClaim>,
        ZorphyKeyMapDigestible<ReturnClaim>,
        ZorphyCompositeKeyDigestible<ReturnClaim, ReturnClaimKey> {
  const _ReturnClaimDescriptor._();

  String get typeName {
    return 'ReturnClaim';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ReturnClaim, Object?>> get principalKeyFields {
    return [
      Field<ReturnClaim, Object?>(
        'orderId',
        (entity) => entity.orderId,
        (entity, value) => entity.copyWith(orderId: value as String),
      ),
      Field<ReturnClaim, Object?>(
        'claimId',
        (entity) => entity.claimId,
        (entity, value) => entity.copyWith(claimId: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(ReturnClaim entity) {
    return <String, Object?>{
      'orderId': entity.orderId,
      'claimId': entity.claimId,
    };
  }

  ZorphyBoundaryResult<void> validateKey(ReturnClaim entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ReturnClaim',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ReturnClaim entity) {
    return _keySegment('orderId', entity.orderId) +
        _keySegment('claimId', entity.claimId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(ReturnClaimKey key) {
    return _keySegment('orderId', key.orderId) +
        _keySegment('claimId', key.claimId);
  }

  Object? keyComponent(ReturnClaim entity, String field) {
    switch (field) {
      case 'orderId':
        return entity.orderId;
      case 'claimId':
        return entity.claimId;
    }
    return null;
  }

  ZorphyBoundaryResult<ReturnClaimKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['orderId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ReturnClaim.orderIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['claimId'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: ReturnClaim.claimIdPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ReturnClaim',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((orderId: c0 as String, claimId: c1 as String));
  }

  List<Field<ReturnClaim, Object?>> get fields {
    return [
      Field<ReturnClaim, Object?>(
        'orderId',
        (entity) => entity.orderId,
        (entity, value) => entity.copyWith(orderId: value as String),
      ),
      Field<ReturnClaim, Object?>(
        'claimId',
        (entity) => entity.claimId,
        (entity, value) => entity.copyWith(claimId: value as String),
      ),
      Field<ReturnClaim, Object?>(
        'reason',
        (entity) => entity.reason,
        (entity, value) => entity.copyWith(reason: value as String),
      ),
      Field<ReturnClaim, Object?>(
        'status',
        (entity) => entity.status,
        (entity, value) => entity.copyWith(status: value as String),
      ),
    ];
  }

  List<ZorphyIndex<ReturnClaim>> get indexes {
    return const <ZorphyIndex<ReturnClaim>>[];
  }

  ZorphyPatch<ReturnClaim> diff(ReturnClaim previous, ReturnClaim next) {
    return ReturnClaimPatch.diff(previous, next);
  }

  ReturnClaim applyPatch(ReturnClaim entity, ZorphyPatch<ReturnClaim> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ReturnClaim entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ReturnClaim> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ReturnClaim.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ReturnClaim>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ReturnClaimPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ReturnClaim>>>(
          (value) => BoundaryOk<ZorphyPatch<ReturnClaim>>(value),
          (error) => BoundaryErr<ZorphyPatch<ReturnClaim>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('orderId', value.orderId) +
            _keySegment('claimId', value.claimId),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<ReturnClaim, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ReturnClaim> a,
    ZorphyPatch<ReturnClaim> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ReturnClaim> composePatches(
    ZorphyPatch<ReturnClaim> base,
    ZorphyPatch<ReturnClaim> next,
  ) {
    return base.compose(next);
  }
}
