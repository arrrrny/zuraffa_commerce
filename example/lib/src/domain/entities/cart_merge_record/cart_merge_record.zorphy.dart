// dart format width=80
part of 'cart_merge_record.dart';

// ignore_for_file: type=lint
final class CartMergeRecord
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  CartMergeRecord.fromTrusted({
    required this.guestSessionId,
    required this.customerId,
    required this.mergedAt,
    required this.mergedLineCount,
    required List<String> droppedVariantKeys,
    required this.outcome,
  }) : droppedVariantKeys = List<String>.unmodifiable(droppedVariantKeys);

  final String guestSessionId;

  final String customerId;

  final DateTime mergedAt;

  final int mergedLineCount;

  final List<String> droppedVariantKeys;

  final String outcome;

  static const CartMergeRecordLenses lenses = CartMergeRecordLenses();

  static const ZorphySingleKeyDescriptor<CartMergeRecord> descriptor =
      _CartMergeRecordDescriptor._();

  static const String guestSessionIdPointer = '/guestSessionId';

  static const String customerIdPointer = '/customerId';

  static const String mergedAtPointer = '/mergedAt';

  static const String mergedLineCountPointer = '/mergedLineCount';

  static const String droppedVariantKeysPointer = '/droppedVariantKeys';

  static const String outcomePointer = '/outcome';

  CartMergeRecordCopyWith get copyWith => _CartMergeRecordCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartMergeRecord &&
        this.guestSessionId == other.guestSessionId &&
        this.customerId == other.customerId &&
        this.mergedAt == other.mergedAt &&
        this.mergedLineCount == other.mergedLineCount &&
        ZorphyCollections.equals(
          this.droppedVariantKeys,
          other.droppedVariantKeys,
        ) &&
        this.outcome == other.outcome;
  }

  @override
  int get hashCode => Object.hashAll([
    guestSessionId,
    customerId,
    mergedAt,
    mergedLineCount,
    ZorphyCollections.hash(droppedVariantKeys),
    outcome,
  ]);

  @override
  String toString() =>
      'CartMergeRecord(guestSessionId: ${guestSessionId}, customerId: ${customerId}, mergedAt: ${mergedAt}, mergedLineCount: ${mergedLineCount}, droppedVariantKeys: ${droppedVariantKeys}, outcome: ${outcome})';

  String get principalKey => guestSessionId;

  static ZorphyBoundaryResult<CartMergeRecord> fromWire(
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
      return BoundaryErr<CartMergeRecord>(
        targetType: 'CartMergeRecord',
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
          'guestSessionId',
          'customerId',
          'mergedAt',
          'mergedLineCount',
          'droppedVariantKeys',
          'outcome',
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
    final Object? raw_guestSessionId = rawMap['guestSessionId'];
    final String? _guestSessionId = _boundaryAs<String>(
      raw_guestSessionId,
      guestSessionIdPointer,
      violations,
    );
    final Object? raw_customerId = rawMap['customerId'];
    final String? _customerId = _boundaryAs<String>(
      raw_customerId,
      customerIdPointer,
      violations,
    );
    final Object? raw_mergedAt = rawMap['mergedAt'];
    final DateTime? _mergedAt = _boundaryDateTime(
      raw_mergedAt,
      mergedAtPointer,
      violations,
    );
    final Object? raw_mergedLineCount = rawMap['mergedLineCount'];
    final int? _mergedLineCount = _boundaryAs<int>(
      raw_mergedLineCount,
      mergedLineCountPointer,
      violations,
    );
    final Object? raw_droppedVariantKeys = rawMap['droppedVariantKeys'];
    List<String>? _droppedVariantKeys;
    final list_droppedVariantKeys = _boundaryList(
      raw_droppedVariantKeys,
      droppedVariantKeysPointer,
      violations,
    );
    if (list_droppedVariantKeys != null) {
      final decoded_droppedVariantKeys = <String>[];
      for (var i = 0; i < list_droppedVariantKeys.length; i++) {
        final path_droppedVariantKeys = droppedVariantKeysPointer + '[$i]';
        final element_droppedVariantKeys = _boundaryAs<String>(
          list_droppedVariantKeys[i],
          path_droppedVariantKeys,
          violations,
        );
        if (element_droppedVariantKeys != null) {
          decoded_droppedVariantKeys.add(element_droppedVariantKeys);
        }
      }
      _droppedVariantKeys = decoded_droppedVariantKeys;
    }
    final Object? raw_outcome = rawMap['outcome'];
    final String? _outcome = _boundaryAs<String>(
      raw_outcome,
      outcomePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CartMergeRecord>(
        targetType: 'CartMergeRecord',
        violations: violations,
      );
    }
    return BoundaryOk<CartMergeRecord>(
      CartMergeRecord.fromTrusted(
        guestSessionId: _guestSessionId!,
        customerId: _customerId!,
        mergedAt: _mergedAt!,
        mergedLineCount: _mergedLineCount!,
        droppedVariantKeys: _droppedVariantKeys!,
        outcome: _outcome!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CartMergeRecord',
      );
    }
    final map = <String, Object?>{};
    map['guestSessionId'] = this.guestSessionId;
    map['customerId'] = this.customerId;
    map['mergedAt'] = this.mergedAt.toIso8601String();
    map['mergedLineCount'] = this.mergedLineCount;
    map['droppedVariantKeys'] = this.droppedVariantKeys;
    map['outcome'] = this.outcome;
    return map;
  }

  static ZorphyBoundaryResult<CartMergeRecord> fromJson(
    Map<String, dynamic> json,
  ) {
    return CartMergeRecord.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CartMergeRecord].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CartMergeRecord, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      guestSessionIdPointer => ZorphyLens<CartMergeRecord, Object?>(
        path: guestSessionIdPointer,
        get: (root) => root.guestSessionId,
        set: (root, value) => root.copyWith(guestSessionId: value as String),
      ),
      customerIdPointer => ZorphyLens<CartMergeRecord, Object?>(
        path: customerIdPointer,
        get: (root) => root.customerId,
        set: (root, value) => root.copyWith(customerId: value as String),
      ),
      mergedAtPointer => ZorphyLens<CartMergeRecord, Object?>(
        path: mergedAtPointer,
        get: (root) => root.mergedAt,
        set: (root, value) => root.copyWith(mergedAt: value as DateTime),
      ),
      mergedLineCountPointer => ZorphyLens<CartMergeRecord, Object?>(
        path: mergedLineCountPointer,
        get: (root) => root.mergedLineCount,
        set: (root, value) => root.copyWith(mergedLineCount: value as int),
      ),
      droppedVariantKeysPointer => ZorphyLens<CartMergeRecord, Object?>(
        path: droppedVariantKeysPointer,
        get: (root) => root.droppedVariantKeys,
        set: (root, value) =>
            root.copyWith(droppedVariantKeys: value as List<String>),
      ),
      outcomePointer => ZorphyLens<CartMergeRecord, Object?>(
        path: outcomePointer,
        get: (root) => root.outcome,
        set: (root, value) => root.copyWith(outcome: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CartMergeRecordCopyWith {
  CartMergeRecord call({
    String? guestSessionId,
    String? customerId,
    DateTime? mergedAt,
    int? mergedLineCount,
    List<String>? droppedVariantKeys,
    String? outcome,
  });
}

final class _CartMergeRecordCopyWith implements CartMergeRecordCopyWith {
  const _CartMergeRecordCopyWith(this._value);

  final CartMergeRecord _value;

  @override
  CartMergeRecord call({
    Object? guestSessionId,
    Object? customerId,
    Object? mergedAt,
    Object? mergedLineCount,
    Object? droppedVariantKeys,
    Object? outcome,
  }) {
    _value;
    return CartMergeRecord.fromTrusted(
      guestSessionId: guestSessionId == null
          ? _value.guestSessionId
          : guestSessionId as String,
      customerId: customerId == null ? _value.customerId : customerId as String,
      mergedAt: mergedAt == null ? _value.mergedAt : mergedAt as DateTime,
      mergedLineCount: mergedLineCount == null
          ? _value.mergedLineCount
          : mergedLineCount as int,
      droppedVariantKeys: droppedVariantKeys == null
          ? _value.droppedVariantKeys
          : droppedVariantKeys as List<String>,
      outcome: outcome == null ? _value.outcome : outcome as String,
    );
  }
}

final class CartMergeRecordPatch implements ZorphyPatch<CartMergeRecord> {
  CartMergeRecordPatch({
    PatchValue<String> guestSessionId = const PatchValue.unchanged(),
    PatchValue<String> customerId = const PatchValue.unchanged(),
    PatchValue<DateTime> mergedAt = const PatchValue.unchanged(),
    PatchValue<int> mergedLineCount = const PatchValue.unchanged(),
    PatchValue<List<String>> droppedVariantKeys = const PatchValue.unchanged(),
    PatchValue<String> outcome = const PatchValue.unchanged(),
  }) : guestSessionId = guestSessionId,
       customerId = customerId,
       mergedAt = mergedAt,
       mergedLineCount = mergedLineCount,
       droppedVariantKeys = droppedVariantKeys,
       outcome = outcome;

  final PatchValue<String> guestSessionId;

  final PatchValue<String> customerId;

  final PatchValue<DateTime> mergedAt;

  final PatchValue<int> mergedLineCount;

  final PatchValue<List<String>> droppedVariantKeys;

  final PatchValue<String> outcome;

  CartMergeRecordPatch withGuestSessionId(String value) {
    return CartMergeRecordPatch(
      guestSessionId: PatchValue.set(value),
      customerId: this.customerId,
      mergedAt: this.mergedAt,
      mergedLineCount: this.mergedLineCount,
      droppedVariantKeys: this.droppedVariantKeys,
      outcome: this.outcome,
    );
  }

  CartMergeRecordPatch withCustomerId(String value) {
    return CartMergeRecordPatch(
      guestSessionId: this.guestSessionId,
      customerId: PatchValue.set(value),
      mergedAt: this.mergedAt,
      mergedLineCount: this.mergedLineCount,
      droppedVariantKeys: this.droppedVariantKeys,
      outcome: this.outcome,
    );
  }

  CartMergeRecordPatch withMergedAt(DateTime value) {
    return CartMergeRecordPatch(
      guestSessionId: this.guestSessionId,
      customerId: this.customerId,
      mergedAt: PatchValue.set(value),
      mergedLineCount: this.mergedLineCount,
      droppedVariantKeys: this.droppedVariantKeys,
      outcome: this.outcome,
    );
  }

  CartMergeRecordPatch withMergedLineCount(int value) {
    return CartMergeRecordPatch(
      guestSessionId: this.guestSessionId,
      customerId: this.customerId,
      mergedAt: this.mergedAt,
      mergedLineCount: PatchValue.set(value),
      droppedVariantKeys: this.droppedVariantKeys,
      outcome: this.outcome,
    );
  }

  CartMergeRecordPatch withDroppedVariantKeys(List<String> value) {
    return CartMergeRecordPatch(
      guestSessionId: this.guestSessionId,
      customerId: this.customerId,
      mergedAt: this.mergedAt,
      mergedLineCount: this.mergedLineCount,
      droppedVariantKeys: PatchValue.set(value),
      outcome: this.outcome,
    );
  }

  CartMergeRecordPatch withOutcome(String value) {
    return CartMergeRecordPatch(
      guestSessionId: this.guestSessionId,
      customerId: this.customerId,
      mergedAt: this.mergedAt,
      mergedLineCount: this.mergedLineCount,
      droppedVariantKeys: this.droppedVariantKeys,
      outcome: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return guestSessionId.isUnchanged &&
        customerId.isUnchanged &&
        mergedAt.isUnchanged &&
        mergedLineCount.isUnchanged &&
        droppedVariantKeys.isUnchanged &&
        outcome.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.guestSessionId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartMergeRecord.guestSessionIdPointer
            : '${CartMergeRecord.guestSessionIdPointer}$pointer',
      );
    }
    for (final pointer in this.customerId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartMergeRecord.customerIdPointer
            : '${CartMergeRecord.customerIdPointer}$pointer',
      );
    }
    for (final pointer in this.mergedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartMergeRecord.mergedAtPointer
            : '${CartMergeRecord.mergedAtPointer}$pointer',
      );
    }
    for (final pointer in this.mergedLineCount.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartMergeRecord.mergedLineCountPointer
            : '${CartMergeRecord.mergedLineCountPointer}$pointer',
      );
    }
    for (final pointer in this.droppedVariantKeys.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartMergeRecord.droppedVariantKeysPointer
            : '${CartMergeRecord.droppedVariantKeysPointer}$pointer',
      );
    }
    for (final pointer in this.outcome.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CartMergeRecord.outcomePointer
            : '${CartMergeRecord.outcomePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CartMergeRecord apply(covariant CartMergeRecord target) {
    if (isEmpty) return target;
    return target.copyWith(
      guestSessionId: this.guestSessionId.isUnchanged
          ? target.guestSessionId
          : this.guestSessionId.valueOrNull,
      customerId: this.customerId.isUnchanged
          ? target.customerId
          : this.customerId.valueOrNull,
      mergedAt: this.mergedAt.isUnchanged
          ? target.mergedAt
          : this.mergedAt.valueOrNull,
      mergedLineCount: this.mergedLineCount.isUnchanged
          ? target.mergedLineCount
          : this.mergedLineCount.valueOrNull,
      droppedVariantKeys: this.droppedVariantKeys.isUnchanged
          ? target.droppedVariantKeys
          : this.droppedVariantKeys.valueOrNull,
      outcome: this.outcome.isUnchanged
          ? target.outcome
          : this.outcome.valueOrNull,
    );
  }

  @override
  CartMergeRecordPatch compose(ZorphyPatch<CartMergeRecord> next) {
    if (next.isEmpty) return this;
    if (next is! CartMergeRecordPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CartMergeRecordPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CartMergeRecordPatch(
      guestSessionId: next.guestSessionId.isUnchanged
          ? this.guestSessionId
          : next.guestSessionId,
      customerId: next.customerId.isUnchanged
          ? this.customerId
          : next.customerId,
      mergedAt: next.mergedAt.isUnchanged ? this.mergedAt : next.mergedAt,
      mergedLineCount: next.mergedLineCount.isUnchanged
          ? this.mergedLineCount
          : next.mergedLineCount,
      droppedVariantKeys: next.droppedVariantKeys.isUnchanged
          ? this.droppedVariantKeys
          : next.droppedVariantKeys,
      outcome: next.outcome.isUnchanged ? this.outcome : next.outcome,
    );
  }

  @override
  CartMergeRecordPatch invert(CartMergeRecord before) {
    return CartMergeRecordPatch(
      guestSessionId: this.guestSessionId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.guestSessionId),
      customerId: this.customerId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customerId),
      mergedAt: this.mergedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.mergedAt),
      mergedLineCount: this.mergedLineCount.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.mergedLineCount),
      droppedVariantKeys: this.droppedVariantKeys.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.droppedVariantKeys),
      outcome: this.outcome.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.outcome),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.guestSessionId.isSet)
      wire['guestSessionId'] = this.guestSessionId.valueOrNull;
    if (this.customerId.isSet) wire['customerId'] = this.customerId.valueOrNull;
    if (this.mergedAt.isSet)
      wire['mergedAt'] = this.mergedAt.valueOrNull?.toIso8601String();
    if (this.mergedLineCount.isSet)
      wire['mergedLineCount'] = this.mergedLineCount.valueOrNull;
    if (this.droppedVariantKeys.isSet)
      wire['droppedVariantKeys'] = this.droppedVariantKeys.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.outcome.isSet) wire['outcome'] = this.outcome.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CartMergeRecord',
      'patchKind': 'CartMergeRecord',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CartMergeRecordPatch diff(
    CartMergeRecord previous,
    CartMergeRecord next,
  ) {
    if (identical(previous, next)) return CartMergeRecordPatch();
    final patch_guestSessionId = previous.guestSessionId != next.guestSessionId
        ? PatchValue<String>.set(next.guestSessionId)
        : const PatchValue<String>.unchanged();
    final patch_customerId = previous.customerId != next.customerId
        ? PatchValue<String>.set(next.customerId)
        : const PatchValue<String>.unchanged();
    final patch_mergedAt = previous.mergedAt != next.mergedAt
        ? PatchValue<DateTime>.set(next.mergedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_mergedLineCount =
        previous.mergedLineCount != next.mergedLineCount
        ? PatchValue<int>.set(next.mergedLineCount)
        : const PatchValue<int>.unchanged();
    final patch_droppedVariantKeys =
        !zorphyCollectionEquals(
          previous.droppedVariantKeys,
          next.droppedVariantKeys,
        )
        ? PatchValue<List<String>>.set(next.droppedVariantKeys)
        : const PatchValue<List<String>>.unchanged();
    final patch_outcome = previous.outcome != next.outcome
        ? PatchValue<String>.set(next.outcome)
        : const PatchValue<String>.unchanged();
    return CartMergeRecordPatch(
      guestSessionId: patch_guestSessionId,
      customerId: patch_customerId,
      mergedAt: patch_mergedAt,
      mergedLineCount: patch_mergedLineCount,
      droppedVariantKeys: patch_droppedVariantKeys,
      outcome: patch_outcome,
    );
  }

  static ZorphyBoundaryResult<CartMergeRecordPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? guestSessionIdValue;
    if (ops != null && ops.containsKey('guestSessionId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['guestSessionId'],
        '$prefix/guestSessionId',
        violations,
      );
      guestSessionIdValue = (() {
        final guestSessionIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/guestSessionId',
          violations,
        );
        return guestSessionIdDecoded == null
            ? null
            : PatchValue<String>.set(guestSessionIdDecoded);
      })();
    }
    PatchValue<String>? customerIdValue;
    if (ops != null && ops.containsKey('customerId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customerId'],
        '$prefix/customerId',
        violations,
      );
      customerIdValue = (() {
        final customerIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/customerId',
          violations,
        );
        return customerIdDecoded == null
            ? null
            : PatchValue<String>.set(customerIdDecoded);
      })();
    }
    PatchValue<DateTime>? mergedAtValue;
    if (ops != null && ops.containsKey('mergedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['mergedAt'],
        '$prefix/mergedAt',
        violations,
      );
      mergedAtValue = (() {
        final mergedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/mergedAt',
          violations,
        );
        return mergedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(mergedAtDecoded);
      })();
    }
    PatchValue<int>? mergedLineCountValue;
    if (ops != null && ops.containsKey('mergedLineCount')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['mergedLineCount'],
        '$prefix/mergedLineCount',
        violations,
      );
      mergedLineCountValue = (() {
        final mergedLineCountDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/mergedLineCount',
          violations,
        );
        return mergedLineCountDecoded == null
            ? null
            : PatchValue<int>.set(mergedLineCountDecoded);
      })();
    }
    PatchValue<List<String>>? droppedVariantKeysValue;
    if (ops != null && ops.containsKey('droppedVariantKeys')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['droppedVariantKeys'],
        '$prefix/droppedVariantKeys',
        violations,
      );
      droppedVariantKeysValue = (() {
        final droppedVariantKeysDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/droppedVariantKeys',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return droppedVariantKeysDecoded == null
            ? null
            : PatchValue<List<String>>.set(droppedVariantKeysDecoded);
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
    if (violations.isNotEmpty) {
      return BoundaryErr<CartMergeRecordPatch>(
        targetType: 'CartMergeRecordPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CartMergeRecordPatch>(
      CartMergeRecordPatch(
        guestSessionId:
            guestSessionIdValue ?? const PatchValue<String>.unchanged(),
        customerId: customerIdValue ?? const PatchValue<String>.unchanged(),
        mergedAt: mergedAtValue ?? const PatchValue<DateTime>.unchanged(),
        mergedLineCount:
            mergedLineCountValue ?? const PatchValue<int>.unchanged(),
        droppedVariantKeys:
            droppedVariantKeysValue ??
            const PatchValue<List<String>>.unchanged(),
        outcome: outcomeValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class CartMergeRecordMockData {
  CartMergeRecordMockData._();

  static CartMergeRecord single({int seed = 0, int depth = 0}) {
    return CartMergeRecord.fromTrusted(
      guestSessionId: 'guestsessionid-${seed}',
      customerId: 'customerid-${seed}',
      mergedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 879)),
      mergedLineCount: seed % 97 + 31,
      droppedVariantKeys: ['droppedvariantkeys-${seed}'],
      outcome: 'outcome-${seed}',
    );
  }

  static CartMergeRecord? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CartMergeRecord> list({int count = 10}) {
    return List<CartMergeRecord>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static CartMergeRecordPatch samplePatch() {
    var patch = CartMergeRecordPatch();
    patch = patch.withGuestSessionId('guestsessionid-${0}');
    patch = patch.withCustomerId('customerid-${0}');
    patch = patch.withMergedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 879)),
    );
    patch = patch.withMergedLineCount(0 % 97 + 31);
    patch = patch.withDroppedVariantKeys(['droppedvariantkeys-${0}']);
    patch = patch.withOutcome('outcome-${0}');
    return patch;
  }
}

class CartMergeRecordWireFixtures {
  CartMergeRecordWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CartMergeRecordMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('guestSessionId'));
    maps.add(Map<String, Object?>.of(base)..['guestSessionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('customerId'));
    maps.add(Map<String, Object?>.of(base)..['customerId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('mergedAt'));
    maps.add(Map<String, Object?>.of(base)..['mergedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('mergedLineCount'));
    maps.add(Map<String, Object?>.of(base)..['mergedLineCount'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('droppedVariantKeys'));
    maps.add(
      Map<String, Object?>.of(base)..['droppedVariantKeys'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..remove('outcome'));
    maps.add(Map<String, Object?>.of(base)..['outcome'] = 12345);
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

/// Typed lenses over [CartMergeRecord] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CartMergeRecord.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CartMergeRecordLenses {
  const CartMergeRecordLenses();

  ZorphyLens<CartMergeRecord, String> get guestSessionId =>
      const ZorphyLens<CartMergeRecord, String>(
        path: CartMergeRecord.guestSessionIdPointer,
        get: _getGuestSessionId,
        set: _setGuestSessionId,
      );

  static String _getGuestSessionId(CartMergeRecord root) => root.guestSessionId;

  static CartMergeRecord _setGuestSessionId(
    CartMergeRecord root,
    String value,
  ) => root.copyWith(guestSessionId: value);

  ZorphyLens<CartMergeRecord, String> get customerId =>
      const ZorphyLens<CartMergeRecord, String>(
        path: CartMergeRecord.customerIdPointer,
        get: _getCustomerId,
        set: _setCustomerId,
      );

  static String _getCustomerId(CartMergeRecord root) => root.customerId;

  static CartMergeRecord _setCustomerId(CartMergeRecord root, String value) =>
      root.copyWith(customerId: value);

  ZorphyLens<CartMergeRecord, DateTime> get mergedAt =>
      const ZorphyLens<CartMergeRecord, DateTime>(
        path: CartMergeRecord.mergedAtPointer,
        get: _getMergedAt,
        set: _setMergedAt,
      );

  static DateTime _getMergedAt(CartMergeRecord root) => root.mergedAt;

  static CartMergeRecord _setMergedAt(CartMergeRecord root, DateTime value) =>
      root.copyWith(mergedAt: value);

  ZorphyLens<CartMergeRecord, int> get mergedLineCount =>
      const ZorphyLens<CartMergeRecord, int>(
        path: CartMergeRecord.mergedLineCountPointer,
        get: _getMergedLineCount,
        set: _setMergedLineCount,
      );

  static int _getMergedLineCount(CartMergeRecord root) => root.mergedLineCount;

  static CartMergeRecord _setMergedLineCount(CartMergeRecord root, int value) =>
      root.copyWith(mergedLineCount: value);

  ZorphyLens<CartMergeRecord, List<String>> get droppedVariantKeys =>
      const ZorphyLens<CartMergeRecord, List<String>>(
        path: CartMergeRecord.droppedVariantKeysPointer,
        get: _getDroppedVariantKeys,
        set: _setDroppedVariantKeys,
      );

  static List<String> _getDroppedVariantKeys(CartMergeRecord root) =>
      root.droppedVariantKeys;

  static CartMergeRecord _setDroppedVariantKeys(
    CartMergeRecord root,
    List<String> value,
  ) => root.copyWith(droppedVariantKeys: value);

  ZorphyLens<CartMergeRecord, String> get outcome =>
      const ZorphyLens<CartMergeRecord, String>(
        path: CartMergeRecord.outcomePointer,
        get: _getOutcome,
        set: _setOutcome,
      );

  static String _getOutcome(CartMergeRecord root) => root.outcome;

  static CartMergeRecord _setOutcome(CartMergeRecord root, String value) =>
      root.copyWith(outcome: value);
}

/// Typed field descriptors over [CartMergeRecord] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CartMergeRecordFields.all`.
abstract final class CartMergeRecordFields {
  static const ZorphyField<CartMergeRecord, String> guestSessionId =
      ZorphyField<CartMergeRecord, String>(
        name: 'guestSessionId',
        jsonKey: 'guestSessionId',
        pointer: CartMergeRecord.guestSessionIdPointer,
        get: _getGuestSessionId,
        set: _setGuestSessionId,
      );

  static const ZorphyField<CartMergeRecord, String> customerId =
      ZorphyField<CartMergeRecord, String>(
        name: 'customerId',
        jsonKey: 'customerId',
        pointer: CartMergeRecord.customerIdPointer,
        get: _getCustomerId,
        set: _setCustomerId,
      );

  static const ZorphyField<CartMergeRecord, DateTime> mergedAt =
      ZorphyField<CartMergeRecord, DateTime>(
        name: 'mergedAt',
        jsonKey: 'mergedAt',
        pointer: CartMergeRecord.mergedAtPointer,
        get: _getMergedAt,
        set: _setMergedAt,
      );

  static const ZorphyField<CartMergeRecord, int> mergedLineCount =
      ZorphyField<CartMergeRecord, int>(
        name: 'mergedLineCount',
        jsonKey: 'mergedLineCount',
        pointer: CartMergeRecord.mergedLineCountPointer,
        get: _getMergedLineCount,
        set: _setMergedLineCount,
      );

  static const ZorphyField<CartMergeRecord, List<String>> droppedVariantKeys =
      ZorphyField<CartMergeRecord, List<String>>(
        name: 'droppedVariantKeys',
        jsonKey: 'droppedVariantKeys',
        pointer: CartMergeRecord.droppedVariantKeysPointer,
        get: _getDroppedVariantKeys,
        set: _setDroppedVariantKeys,
      );

  static const ZorphyField<CartMergeRecord, String> outcome =
      ZorphyField<CartMergeRecord, String>(
        name: 'outcome',
        jsonKey: 'outcome',
        pointer: CartMergeRecord.outcomePointer,
        get: _getOutcome,
        set: _setOutcome,
      );

  static final List<ZorphyField<CartMergeRecord, Object?>> all =
      List.unmodifiable([
        guestSessionId.asObject,
        customerId.asObject,
        mergedAt.asObject,
        mergedLineCount.asObject,
        droppedVariantKeys.asObject,
        outcome.asObject,
      ]);

  static String _getGuestSessionId(CartMergeRecord root) => root.guestSessionId;

  static CartMergeRecord _setGuestSessionId(
    CartMergeRecord root,
    String value,
  ) => root.copyWith(guestSessionId: value);

  static String _getCustomerId(CartMergeRecord root) => root.customerId;

  static CartMergeRecord _setCustomerId(CartMergeRecord root, String value) =>
      root.copyWith(customerId: value);

  static DateTime _getMergedAt(CartMergeRecord root) => root.mergedAt;

  static CartMergeRecord _setMergedAt(CartMergeRecord root, DateTime value) =>
      root.copyWith(mergedAt: value);

  static int _getMergedLineCount(CartMergeRecord root) => root.mergedLineCount;

  static CartMergeRecord _setMergedLineCount(CartMergeRecord root, int value) =>
      root.copyWith(mergedLineCount: value);

  static List<String> _getDroppedVariantKeys(CartMergeRecord root) =>
      root.droppedVariantKeys;

  static CartMergeRecord _setDroppedVariantKeys(
    CartMergeRecord root,
    List<String> value,
  ) => root.copyWith(droppedVariantKeys: value);

  static String _getOutcome(CartMergeRecord root) => root.outcome;

  static CartMergeRecord _setOutcome(CartMergeRecord root, String value) =>
      root.copyWith(outcome: value);
}

/// The reflection-free descriptor for [CartMergeRecord] (issue #251).
final class _CartMergeRecordDescriptor
    implements
        ZorphySingleKeyDescriptor<CartMergeRecord>,
        ZorphyPatchWireDecodable<CartMergeRecord>,
        ZorphyKeyMapDigestible<CartMergeRecord>,
        ZorphySingleKeyDigestible<CartMergeRecord> {
  const _CartMergeRecordDescriptor._();

  String get typeName {
    return 'CartMergeRecord';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<CartMergeRecord, Object?>> get principalKeyFields {
    return [
      Field<CartMergeRecord, Object?>(
        'guestSessionId',
        (entity) => entity.guestSessionId,
        (entity, value) => entity.copyWith(guestSessionId: value as String),
      ),
    ];
  }

  Field<CartMergeRecord, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(CartMergeRecord entity) {
    return <String, Object?>{'guestSessionId': entity.guestSessionId};
  }

  ZorphyBoundaryResult<void> validateKey(CartMergeRecord entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CartMergeRecord',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CartMergeRecord entity) {
    return _keySegment('guestSessionId', entity.guestSessionId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'guestSessionId', 'expected String');
    }
    return _keySegment('guestSessionId', key);
  }

  Object? keyComponent(CartMergeRecord entity, String field) {
    switch (field) {
      case 'guestSessionId':
        return entity.guestSessionId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['guestSessionId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: CartMergeRecord.guestSessionIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CartMergeRecord',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<CartMergeRecord, Object?>> get fields {
    return [
      Field<CartMergeRecord, Object?>(
        'guestSessionId',
        (entity) => entity.guestSessionId,
        (entity, value) => entity.copyWith(guestSessionId: value as String),
      ),
      Field<CartMergeRecord, Object?>(
        'customerId',
        (entity) => entity.customerId,
        (entity, value) => entity.copyWith(customerId: value as String),
      ),
      Field<CartMergeRecord, Object?>(
        'mergedAt',
        (entity) => entity.mergedAt,
        (entity, value) => entity.copyWith(mergedAt: value as DateTime),
      ),
      Field<CartMergeRecord, Object?>(
        'mergedLineCount',
        (entity) => entity.mergedLineCount,
        (entity, value) => entity.copyWith(mergedLineCount: value as int),
      ),
      Field<CartMergeRecord, Object?>(
        'droppedVariantKeys',
        (entity) => entity.droppedVariantKeys,
        (entity, value) =>
            entity.copyWith(droppedVariantKeys: value as List<String>),
      ),
      Field<CartMergeRecord, Object?>(
        'outcome',
        (entity) => entity.outcome,
        (entity, value) => entity.copyWith(outcome: value as String),
      ),
    ];
  }

  List<ZorphyIndex<CartMergeRecord>> get indexes {
    return const <ZorphyIndex<CartMergeRecord>>[];
  }

  ZorphyPatch<CartMergeRecord> diff(
    CartMergeRecord previous,
    CartMergeRecord next,
  ) {
    return CartMergeRecordPatch.diff(previous, next);
  }

  CartMergeRecord applyPatch(
    CartMergeRecord entity,
    ZorphyPatch<CartMergeRecord> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CartMergeRecord entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CartMergeRecord> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CartMergeRecord.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CartMergeRecord>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CartMergeRecordPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CartMergeRecord>>>(
          (value) => BoundaryOk<ZorphyPatch<CartMergeRecord>>(value),
          (error) => BoundaryErr<ZorphyPatch<CartMergeRecord>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('guestSessionId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(CartMergeRecord entity) {
    return entity.guestSessionId;
  }

  Field<CartMergeRecord, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CartMergeRecord> a,
    ZorphyPatch<CartMergeRecord> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<CartMergeRecord> composePatches(
    ZorphyPatch<CartMergeRecord> base,
    ZorphyPatch<CartMergeRecord> next,
  ) {
    return base.compose(next);
  }
}
