// dart format width=80
part of 'inventory_item.dart';

// ignore_for_file: type=lint
typedef InventoryItemKey = ({String warehouseId, String sku});

final class InventoryItem
    implements ZorphyEntityBase<InventoryItemKey>, ZorphyBoundedWireEncodable {
  const InventoryItem.fromTrusted({
    required this.warehouseId,
    required this.sku,
    required this.onHand,
    required this.reserved,
    required this.backordered,
  });

  final String warehouseId;

  final String sku;

  final int onHand;

  final int reserved;

  final bool backordered;

  static const InventoryItemLenses lenses = InventoryItemLenses();

  static const ZorphyCompositeKeyDescriptor<InventoryItem, InventoryItemKey>
  descriptor = _InventoryItemDescriptor._();

  static const String warehouseIdPointer = '/warehouseId';

  static const String skuPointer = '/sku';

  static const String onHandPointer = '/onHand';

  static const String reservedPointer = '/reserved';

  static const String backorderedPointer = '/backordered';

  InventoryItemCopyWith get copyWith => _InventoryItemCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InventoryItem &&
        this.warehouseId == other.warehouseId &&
        this.sku == other.sku &&
        this.onHand == other.onHand &&
        this.reserved == other.reserved &&
        this.backordered == other.backordered;
  }

  @override
  int get hashCode =>
      Object.hashAll([warehouseId, sku, onHand, reserved, backordered]);

  @override
  String toString() =>
      'InventoryItem(warehouseId: ${warehouseId}, sku: ${sku}, onHand: ${onHand}, reserved: ${reserved}, backordered: ${backordered})';

  InventoryItemKey get principalKey => (warehouseId: warehouseId, sku: sku);

  static ZorphyBoundaryResult<InventoryItem> fromWire(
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
      return BoundaryErr<InventoryItem>(
        targetType: 'InventoryItem',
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
          'warehouseId',
          'sku',
          'onHand',
          'reserved',
          'backordered',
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
    final Object? raw_warehouseId = rawMap['warehouseId'];
    final String? _warehouseId = _boundaryAs<String>(
      raw_warehouseId,
      warehouseIdPointer,
      violations,
    );
    final Object? raw_sku = rawMap['sku'];
    final String? _sku = _boundaryAs<String>(raw_sku, skuPointer, violations);
    final Object? raw_onHand = rawMap['onHand'];
    final int? _onHand = _boundaryAs<int>(
      raw_onHand,
      onHandPointer,
      violations,
    );
    final Object? raw_reserved = rawMap['reserved'];
    final int? _reserved = _boundaryAs<int>(
      raw_reserved,
      reservedPointer,
      violations,
    );
    final Object? raw_backordered = rawMap['backordered'];
    final bool? _backordered = _boundaryAs<bool>(
      raw_backordered,
      backorderedPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<InventoryItem>(
        targetType: 'InventoryItem',
        violations: violations,
      );
    }
    return BoundaryOk<InventoryItem>(
      InventoryItem.fromTrusted(
        warehouseId: _warehouseId!,
        sku: _sku!,
        onHand: _onHand!,
        reserved: _reserved!,
        backordered: _backordered!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding InventoryItem',
      );
    }
    final map = <String, Object?>{};
    map['warehouseId'] = this.warehouseId;
    map['sku'] = this.sku;
    map['onHand'] = this.onHand;
    map['reserved'] = this.reserved;
    map['backordered'] = this.backordered;
    return map;
  }

  static ZorphyBoundaryResult<InventoryItem> fromJson(
    Map<String, dynamic> json,
  ) {
    return InventoryItem.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [InventoryItem].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<InventoryItem, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      warehouseIdPointer => ZorphyLens<InventoryItem, Object?>(
        path: warehouseIdPointer,
        get: (root) => root.warehouseId,
        set: (root, value) => root.copyWith(warehouseId: value as String),
      ),
      skuPointer => ZorphyLens<InventoryItem, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      onHandPointer => ZorphyLens<InventoryItem, Object?>(
        path: onHandPointer,
        get: (root) => root.onHand,
        set: (root, value) => root.copyWith(onHand: value as int),
      ),
      reservedPointer => ZorphyLens<InventoryItem, Object?>(
        path: reservedPointer,
        get: (root) => root.reserved,
        set: (root, value) => root.copyWith(reserved: value as int),
      ),
      backorderedPointer => ZorphyLens<InventoryItem, Object?>(
        path: backorderedPointer,
        get: (root) => root.backordered,
        set: (root, value) => root.copyWith(backordered: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class InventoryItemCopyWith {
  InventoryItem call({
    String? warehouseId,
    String? sku,
    int? onHand,
    int? reserved,
    bool? backordered,
  });
}

final class _InventoryItemCopyWith implements InventoryItemCopyWith {
  const _InventoryItemCopyWith(this._value);

  final InventoryItem _value;

  @override
  InventoryItem call({
    Object? warehouseId,
    Object? sku,
    Object? onHand,
    Object? reserved,
    Object? backordered,
  }) {
    _value;
    return InventoryItem.fromTrusted(
      warehouseId: warehouseId == null
          ? _value.warehouseId
          : warehouseId as String,
      sku: sku == null ? _value.sku : sku as String,
      onHand: onHand == null ? _value.onHand : onHand as int,
      reserved: reserved == null ? _value.reserved : reserved as int,
      backordered: backordered == null
          ? _value.backordered
          : backordered as bool,
    );
  }
}

final class InventoryItemPatch implements ZorphyPatch<InventoryItem> {
  InventoryItemPatch({
    PatchValue<String> warehouseId = const PatchValue.unchanged(),
    PatchValue<String> sku = const PatchValue.unchanged(),
    PatchValue<int> onHand = const PatchValue.unchanged(),
    PatchValue<int> reserved = const PatchValue.unchanged(),
    PatchValue<bool> backordered = const PatchValue.unchanged(),
  }) : warehouseId = warehouseId,
       sku = sku,
       onHand = onHand,
       reserved = reserved,
       backordered = backordered;

  final PatchValue<String> warehouseId;

  final PatchValue<String> sku;

  final PatchValue<int> onHand;

  final PatchValue<int> reserved;

  final PatchValue<bool> backordered;

  InventoryItemPatch withWarehouseId(String value) {
    return InventoryItemPatch(
      warehouseId: PatchValue.set(value),
      sku: this.sku,
      onHand: this.onHand,
      reserved: this.reserved,
      backordered: this.backordered,
    );
  }

  InventoryItemPatch withSku(String value) {
    return InventoryItemPatch(
      warehouseId: this.warehouseId,
      sku: PatchValue.set(value),
      onHand: this.onHand,
      reserved: this.reserved,
      backordered: this.backordered,
    );
  }

  InventoryItemPatch withOnHand(int value) {
    return InventoryItemPatch(
      warehouseId: this.warehouseId,
      sku: this.sku,
      onHand: PatchValue.set(value),
      reserved: this.reserved,
      backordered: this.backordered,
    );
  }

  InventoryItemPatch withReserved(int value) {
    return InventoryItemPatch(
      warehouseId: this.warehouseId,
      sku: this.sku,
      onHand: this.onHand,
      reserved: PatchValue.set(value),
      backordered: this.backordered,
    );
  }

  InventoryItemPatch withBackordered(bool value) {
    return InventoryItemPatch(
      warehouseId: this.warehouseId,
      sku: this.sku,
      onHand: this.onHand,
      reserved: this.reserved,
      backordered: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return warehouseId.isUnchanged &&
        sku.isUnchanged &&
        onHand.isUnchanged &&
        reserved.isUnchanged &&
        backordered.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.warehouseId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? InventoryItem.warehouseIdPointer
            : '${InventoryItem.warehouseIdPointer}$pointer',
      );
    }
    for (final pointer in this.sku.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? InventoryItem.skuPointer
            : '${InventoryItem.skuPointer}$pointer',
      );
    }
    for (final pointer in this.onHand.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? InventoryItem.onHandPointer
            : '${InventoryItem.onHandPointer}$pointer',
      );
    }
    for (final pointer in this.reserved.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? InventoryItem.reservedPointer
            : '${InventoryItem.reservedPointer}$pointer',
      );
    }
    for (final pointer in this.backordered.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? InventoryItem.backorderedPointer
            : '${InventoryItem.backorderedPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  InventoryItem apply(covariant InventoryItem target) {
    if (isEmpty) return target;
    return target.copyWith(
      warehouseId: this.warehouseId.isUnchanged
          ? target.warehouseId
          : this.warehouseId.valueOrNull,
      sku: this.sku.isUnchanged ? target.sku : this.sku.valueOrNull,
      onHand: this.onHand.isUnchanged ? target.onHand : this.onHand.valueOrNull,
      reserved: this.reserved.isUnchanged
          ? target.reserved
          : this.reserved.valueOrNull,
      backordered: this.backordered.isUnchanged
          ? target.backordered
          : this.backordered.valueOrNull,
    );
  }

  @override
  InventoryItemPatch compose(ZorphyPatch<InventoryItem> next) {
    if (next.isEmpty) return this;
    if (next is! InventoryItemPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'InventoryItemPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return InventoryItemPatch(
      warehouseId: next.warehouseId.isUnchanged
          ? this.warehouseId
          : next.warehouseId,
      sku: next.sku.isUnchanged ? this.sku : next.sku,
      onHand: next.onHand.isUnchanged ? this.onHand : next.onHand,
      reserved: next.reserved.isUnchanged ? this.reserved : next.reserved,
      backordered: next.backordered.isUnchanged
          ? this.backordered
          : next.backordered,
    );
  }

  @override
  InventoryItemPatch invert(InventoryItem before) {
    return InventoryItemPatch(
      warehouseId: this.warehouseId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.warehouseId),
      sku: this.sku.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sku),
      onHand: this.onHand.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.onHand),
      reserved: this.reserved.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.reserved),
      backordered: this.backordered.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.backordered),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.warehouseId.isSet)
      wire['warehouseId'] = this.warehouseId.valueOrNull;
    if (this.sku.isSet) wire['sku'] = this.sku.valueOrNull;
    if (this.onHand.isSet) wire['onHand'] = this.onHand.valueOrNull;
    if (this.reserved.isSet) wire['reserved'] = this.reserved.valueOrNull;
    if (this.backordered.isSet)
      wire['backordered'] = this.backordered.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'InventoryItem',
      'patchKind': 'InventoryItem',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static InventoryItemPatch diff(InventoryItem previous, InventoryItem next) {
    if (identical(previous, next)) return InventoryItemPatch();
    final patch_warehouseId = previous.warehouseId != next.warehouseId
        ? PatchValue<String>.set(next.warehouseId)
        : const PatchValue<String>.unchanged();
    final patch_sku = previous.sku != next.sku
        ? PatchValue<String>.set(next.sku)
        : const PatchValue<String>.unchanged();
    final patch_onHand = previous.onHand != next.onHand
        ? PatchValue<int>.set(next.onHand)
        : const PatchValue<int>.unchanged();
    final patch_reserved = previous.reserved != next.reserved
        ? PatchValue<int>.set(next.reserved)
        : const PatchValue<int>.unchanged();
    final patch_backordered = previous.backordered != next.backordered
        ? PatchValue<bool>.set(next.backordered)
        : const PatchValue<bool>.unchanged();
    return InventoryItemPatch(
      warehouseId: patch_warehouseId,
      sku: patch_sku,
      onHand: patch_onHand,
      reserved: patch_reserved,
      backordered: patch_backordered,
    );
  }

  static ZorphyBoundaryResult<InventoryItemPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? warehouseIdValue;
    if (ops != null && ops.containsKey('warehouseId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['warehouseId'],
        '$prefix/warehouseId',
        violations,
      );
      warehouseIdValue = (() {
        final warehouseIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/warehouseId',
          violations,
        );
        return warehouseIdDecoded == null
            ? null
            : PatchValue<String>.set(warehouseIdDecoded);
      })();
    }
    PatchValue<String>? skuValue;
    if (ops != null && ops.containsKey('sku')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sku'],
        '$prefix/sku',
        violations,
      );
      skuValue = (() {
        final skuDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sku',
          violations,
        );
        return skuDecoded == null ? null : PatchValue<String>.set(skuDecoded);
      })();
    }
    PatchValue<int>? onHandValue;
    if (ops != null && ops.containsKey('onHand')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['onHand'],
        '$prefix/onHand',
        violations,
      );
      onHandValue = (() {
        final onHandDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/onHand',
          violations,
        );
        return onHandDecoded == null
            ? null
            : PatchValue<int>.set(onHandDecoded);
      })();
    }
    PatchValue<int>? reservedValue;
    if (ops != null && ops.containsKey('reserved')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['reserved'],
        '$prefix/reserved',
        violations,
      );
      reservedValue = (() {
        final reservedDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/reserved',
          violations,
        );
        return reservedDecoded == null
            ? null
            : PatchValue<int>.set(reservedDecoded);
      })();
    }
    PatchValue<bool>? backorderedValue;
    if (ops != null && ops.containsKey('backordered')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['backordered'],
        '$prefix/backordered',
        violations,
      );
      backorderedValue = (() {
        final backorderedDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/backordered',
          violations,
        );
        return backorderedDecoded == null
            ? null
            : PatchValue<bool>.set(backorderedDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<InventoryItemPatch>(
        targetType: 'InventoryItemPatch',
        violations: violations,
      );
    }
    return BoundaryOk<InventoryItemPatch>(
      InventoryItemPatch(
        warehouseId: warehouseIdValue ?? const PatchValue<String>.unchanged(),
        sku: skuValue ?? const PatchValue<String>.unchanged(),
        onHand: onHandValue ?? const PatchValue<int>.unchanged(),
        reserved: reservedValue ?? const PatchValue<int>.unchanged(),
        backordered: backorderedValue ?? const PatchValue<bool>.unchanged(),
      ),
    );
  }
}

class InventoryItemMockData {
  InventoryItemMockData._();

  static InventoryItem single({
    int seed = 0,
    int depth = 0,
    InventoryItemKey? key,
  }) {
    return InventoryItem.fromTrusted(
      warehouseId: key != null ? key.warehouseId : 'warehouseid-${seed}',
      sku: key != null ? key.sku : 'sku-${seed}',
      onHand: seed % 97 + 750,
      reserved: seed % 97 + 224,
      backordered: seed.isEven,
    );
  }

  static InventoryItem? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<InventoryItem> list({int count = 10}) {
    return List<InventoryItem>.generate(count, (index) => single(seed: index));
  }

  static InventoryItemPatch samplePatch() {
    var patch = InventoryItemPatch();
    patch = patch.withWarehouseId('warehouseid-${0}');
    patch = patch.withSku('sku-${0}');
    patch = patch.withOnHand(0 % 97 + 750);
    patch = patch.withReserved(0 % 97 + 224);
    patch = patch.withBackordered(0.isEven);
    return patch;
  }
}

class InventoryItemWireFixtures {
  InventoryItemWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return InventoryItemMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('warehouseId'));
    maps.add(Map<String, Object?>.of(base)..['warehouseId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('onHand'));
    maps.add(Map<String, Object?>.of(base)..['onHand'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('reserved'));
    maps.add(Map<String, Object?>.of(base)..['reserved'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('backordered'));
    maps.add(Map<String, Object?>.of(base)..['backordered'] = 'not-a-bool');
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

/// Typed lenses over [InventoryItem] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `InventoryItem.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class InventoryItemLenses {
  const InventoryItemLenses();

  ZorphyLens<InventoryItem, String> get warehouseId =>
      const ZorphyLens<InventoryItem, String>(
        path: InventoryItem.warehouseIdPointer,
        get: _getWarehouseId,
        set: _setWarehouseId,
      );

  static String _getWarehouseId(InventoryItem root) => root.warehouseId;

  static InventoryItem _setWarehouseId(InventoryItem root, String value) =>
      root.copyWith(warehouseId: value);

  ZorphyLens<InventoryItem, String> get sku =>
      const ZorphyLens<InventoryItem, String>(
        path: InventoryItem.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String _getSku(InventoryItem root) => root.sku;

  static InventoryItem _setSku(InventoryItem root, String value) =>
      root.copyWith(sku: value);

  ZorphyLens<InventoryItem, int> get onHand =>
      const ZorphyLens<InventoryItem, int>(
        path: InventoryItem.onHandPointer,
        get: _getOnHand,
        set: _setOnHand,
      );

  static int _getOnHand(InventoryItem root) => root.onHand;

  static InventoryItem _setOnHand(InventoryItem root, int value) =>
      root.copyWith(onHand: value);

  ZorphyLens<InventoryItem, int> get reserved =>
      const ZorphyLens<InventoryItem, int>(
        path: InventoryItem.reservedPointer,
        get: _getReserved,
        set: _setReserved,
      );

  static int _getReserved(InventoryItem root) => root.reserved;

  static InventoryItem _setReserved(InventoryItem root, int value) =>
      root.copyWith(reserved: value);

  ZorphyLens<InventoryItem, bool> get backordered =>
      const ZorphyLens<InventoryItem, bool>(
        path: InventoryItem.backorderedPointer,
        get: _getBackordered,
        set: _setBackordered,
      );

  static bool _getBackordered(InventoryItem root) => root.backordered;

  static InventoryItem _setBackordered(InventoryItem root, bool value) =>
      root.copyWith(backordered: value);
}

/// Typed field descriptors over [InventoryItem] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `InventoryItemFields.all`.
abstract final class InventoryItemFields {
  static const ZorphyField<InventoryItem, String> warehouseId =
      ZorphyField<InventoryItem, String>(
        name: 'warehouseId',
        jsonKey: 'warehouseId',
        pointer: InventoryItem.warehouseIdPointer,
        get: _getWarehouseId,
        set: _setWarehouseId,
      );

  static const ZorphyField<InventoryItem, String> sku =
      ZorphyField<InventoryItem, String>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: InventoryItem.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<InventoryItem, int> onHand =
      ZorphyField<InventoryItem, int>(
        name: 'onHand',
        jsonKey: 'onHand',
        pointer: InventoryItem.onHandPointer,
        get: _getOnHand,
        set: _setOnHand,
      );

  static const ZorphyField<InventoryItem, int> reserved =
      ZorphyField<InventoryItem, int>(
        name: 'reserved',
        jsonKey: 'reserved',
        pointer: InventoryItem.reservedPointer,
        get: _getReserved,
        set: _setReserved,
      );

  static const ZorphyField<InventoryItem, bool> backordered =
      ZorphyField<InventoryItem, bool>(
        name: 'backordered',
        jsonKey: 'backordered',
        pointer: InventoryItem.backorderedPointer,
        get: _getBackordered,
        set: _setBackordered,
      );

  static final List<ZorphyField<InventoryItem, Object?>> all =
      List.unmodifiable([
        warehouseId.asObject,
        sku.asObject,
        onHand.asObject,
        reserved.asObject,
        backordered.asObject,
      ]);

  static const InventoryItemKeyField key = InventoryItemKeyField();

  static String _getWarehouseId(InventoryItem root) => root.warehouseId;

  static InventoryItem _setWarehouseId(InventoryItem root, String value) =>
      root.copyWith(warehouseId: value);

  static String _getSku(InventoryItem root) => root.sku;

  static InventoryItem _setSku(InventoryItem root, String value) =>
      root.copyWith(sku: value);

  static int _getOnHand(InventoryItem root) => root.onHand;

  static InventoryItem _setOnHand(InventoryItem root, int value) =>
      root.copyWith(onHand: value);

  static int _getReserved(InventoryItem root) => root.reserved;

  static InventoryItem _setReserved(InventoryItem root, int value) =>
      root.copyWith(reserved: value);

  static bool _getBackordered(InventoryItem root) => root.backordered;

  static InventoryItem _setBackordered(InventoryItem root, bool value) =>
      root.copyWith(backordered: value);
}

/// The composite principal-key field of [InventoryItem]
/// (zorphy#997).
final class InventoryItemKeyField {
  const InventoryItemKeyField();

  ZorphyFilter<InventoryItem> equals({
    required String warehouseId,
    required String sku,
  }) {
    return ZorphyAnd<InventoryItem>(<ZorphyFilter<InventoryItem>>[
      InventoryItemFields.warehouseId.equals(warehouseId),
      InventoryItemFields.sku.equals(sku),
    ]);
  }

  ZorphyFilter<InventoryItem> isIn(Iterable<InventoryItemKey> keys) {
    return ZorphyOr<InventoryItem>([
      for (final key in keys)
        equals(warehouseId: key.warehouseId, sku: key.sku),
    ]);
  }

  ZorphyKeySort<InventoryItem> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<InventoryItem>(
      components: [
        InventoryItemFields.warehouseId.asObject,
        InventoryItemFields.sku.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<InventoryItem> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<InventoryItem>(
      components: [
        InventoryItemFields.warehouseId.asObject,
        InventoryItemFields.sku.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [InventoryItem] (issue #251).
final class _InventoryItemDescriptor
    implements
        ZorphyCompositeKeyDescriptor<InventoryItem, InventoryItemKey>,
        ZorphyPatchWireDecodable<InventoryItem>,
        ZorphyKeyMapDigestible<InventoryItem>,
        ZorphyCompositeKeyDigestible<InventoryItem, InventoryItemKey> {
  const _InventoryItemDescriptor._();

  String get typeName {
    return 'InventoryItem';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<InventoryItem, Object?>> get principalKeyFields {
    return [
      Field<InventoryItem, Object?>(
        'warehouseId',
        (entity) => entity.warehouseId,
        (entity, value) => entity.copyWith(warehouseId: value as String),
      ),
      Field<InventoryItem, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(InventoryItem entity) {
    return <String, Object?>{
      'warehouseId': entity.warehouseId,
      'sku': entity.sku,
    };
  }

  ZorphyBoundaryResult<void> validateKey(InventoryItem entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'InventoryItem',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(InventoryItem entity) {
    return _keySegment('warehouseId', entity.warehouseId) +
        _keySegment('sku', entity.sku);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(InventoryItemKey key) {
    return _keySegment('warehouseId', key.warehouseId) +
        _keySegment('sku', key.sku);
  }

  Object? keyComponent(InventoryItem entity, String field) {
    switch (field) {
      case 'warehouseId':
        return entity.warehouseId;
      case 'sku':
        return entity.sku;
    }
    return null;
  }

  ZorphyBoundaryResult<InventoryItemKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['warehouseId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: InventoryItem.warehouseIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['sku'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: InventoryItem.skuPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'InventoryItem',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((warehouseId: c0 as String, sku: c1 as String));
  }

  List<Field<InventoryItem, Object?>> get fields {
    return [
      Field<InventoryItem, Object?>(
        'warehouseId',
        (entity) => entity.warehouseId,
        (entity, value) => entity.copyWith(warehouseId: value as String),
      ),
      Field<InventoryItem, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      Field<InventoryItem, Object?>(
        'onHand',
        (entity) => entity.onHand,
        (entity, value) => entity.copyWith(onHand: value as int),
      ),
      Field<InventoryItem, Object?>(
        'reserved',
        (entity) => entity.reserved,
        (entity, value) => entity.copyWith(reserved: value as int),
      ),
      Field<InventoryItem, Object?>(
        'backordered',
        (entity) => entity.backordered,
        (entity, value) => entity.copyWith(backordered: value as bool),
      ),
    ];
  }

  List<ZorphyIndex<InventoryItem>> get indexes {
    return const <ZorphyIndex<InventoryItem>>[];
  }

  ZorphyPatch<InventoryItem> diff(InventoryItem previous, InventoryItem next) {
    return InventoryItemPatch.diff(previous, next);
  }

  InventoryItem applyPatch(
    InventoryItem entity,
    ZorphyPatch<InventoryItem> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(InventoryItem entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<InventoryItem> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return InventoryItem.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<InventoryItem>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return InventoryItemPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<InventoryItem>>>(
          (value) => BoundaryOk<ZorphyPatch<InventoryItem>>(value),
          (error) => BoundaryErr<ZorphyPatch<InventoryItem>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('warehouseId', value.warehouseId) +
            _keySegment('sku', value.sku),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<InventoryItem, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<InventoryItem> a,
    ZorphyPatch<InventoryItem> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<InventoryItem> composePatches(
    ZorphyPatch<InventoryItem> base,
    ZorphyPatch<InventoryItem> next,
  ) {
    return base.compose(next);
  }
}
