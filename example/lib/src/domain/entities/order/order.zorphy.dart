// dart format width=80
part of 'order.dart';

// ignore_for_file: type=lint
final class Order
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Order.fromTrusted({
    required this.orderId,
    required this.checkoutId,
    required this.total,
    required this.status,
    required this.placedAt,
  });

  final String orderId;

  final String checkoutId;

  final ZfaMoney total;

  final String status;

  final DateTime placedAt;

  static const OrderLenses lenses = OrderLenses();

  static const ZorphySingleKeyDescriptor<Order> descriptor =
      _OrderDescriptor._();

  static const String orderIdPointer = '/orderId';

  static const String checkoutIdPointer = '/checkoutId';

  static const String totalPointer = '/total';

  static const String statusPointer = '/status';

  static const String placedAtPointer = '/placedAt';

  OrderCopyWith get copyWith => _OrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order &&
        this.orderId == other.orderId &&
        this.checkoutId == other.checkoutId &&
        this.total == other.total &&
        this.status == other.status &&
        this.placedAt == other.placedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([orderId, checkoutId, total, status, placedAt]);

  @override
  String toString() =>
      'Order(orderId: ${orderId}, checkoutId: ${checkoutId}, total: ${total}, status: ${status}, placedAt: ${placedAt})';

  String get principalKey => orderId;

  static ZorphyBoundaryResult<Order> fromWire(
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
      return BoundaryErr<Order>(
        targetType: 'Order',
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
          'orderId',
          'checkoutId',
          'total',
          'status',
          'placedAt',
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
    final Object? raw_orderId = rawMap['orderId'];
    final String? _orderId = _boundaryAs<String>(
      raw_orderId,
      orderIdPointer,
      violations,
    );
    final Object? raw_checkoutId = rawMap['checkoutId'];
    final String? _checkoutId = _boundaryAs<String>(
      raw_checkoutId,
      checkoutIdPointer,
      violations,
    );
    final Object? raw_total = rawMap['total'];
    ZfaMoney? _total;
    final map_total = _boundaryObject(raw_total, totalPointer, violations);
    if (map_total != null) {
      ZfaMoney.fromWire(
        map_total,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _total = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, totalPointer)),
      );
    }
    final Object? raw_status = rawMap['status'];
    final String? _status = _boundaryAs<String>(
      raw_status,
      statusPointer,
      violations,
    );
    final Object? raw_placedAt = rawMap['placedAt'];
    final DateTime? _placedAt = _boundaryDateTime(
      raw_placedAt,
      placedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Order>(targetType: 'Order', violations: violations);
    }
    return BoundaryOk<Order>(
      Order.fromTrusted(
        orderId: _orderId!,
        checkoutId: _checkoutId!,
        total: _total!,
        status: _status!,
        placedAt: _placedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Order',
      );
    }
    final map = <String, Object?>{};
    map['orderId'] = this.orderId;
    map['checkoutId'] = this.checkoutId;
    map['total'] = this.total.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['status'] = this.status;
    map['placedAt'] = this.placedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Order> fromJson(Map<String, dynamic> json) {
    return Order.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Order].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Order, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      orderIdPointer => ZorphyLens<Order, Object?>(
        path: orderIdPointer,
        get: (root) => root.orderId,
        set: (root, value) => root.copyWith(orderId: value as String),
      ),
      checkoutIdPointer => ZorphyLens<Order, Object?>(
        path: checkoutIdPointer,
        get: (root) => root.checkoutId,
        set: (root, value) => root.copyWith(checkoutId: value as String),
      ),
      totalPointer => ZorphyLens<Order, Object?>(
        path: totalPointer,
        get: (root) => root.total,
        set: (root, value) => root.copyWith(total: value as ZfaMoney),
      ),
      statusPointer => ZorphyLens<Order, Object?>(
        path: statusPointer,
        get: (root) => root.status,
        set: (root, value) => root.copyWith(status: value as String),
      ),
      placedAtPointer => ZorphyLens<Order, Object?>(
        path: placedAtPointer,
        get: (root) => root.placedAt,
        set: (root, value) => root.copyWith(placedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderCopyWith {
  Order call({
    String? orderId,
    String? checkoutId,
    ZfaMoney? total,
    String? status,
    DateTime? placedAt,
  });
}

final class _OrderCopyWith implements OrderCopyWith {
  const _OrderCopyWith(this._value);

  final Order _value;

  @override
  Order call({
    Object? orderId,
    Object? checkoutId,
    Object? total,
    Object? status,
    Object? placedAt,
  }) {
    _value;
    return Order.fromTrusted(
      orderId: orderId == null ? _value.orderId : orderId as String,
      checkoutId: checkoutId == null ? _value.checkoutId : checkoutId as String,
      total: total == null ? _value.total : total as ZfaMoney,
      status: status == null ? _value.status : status as String,
      placedAt: placedAt == null ? _value.placedAt : placedAt as DateTime,
    );
  }
}

final class OrderPatch implements ZorphyPatch<Order> {
  OrderPatch({
    PatchValue<String> orderId = const PatchValue.unchanged(),
    PatchValue<String> checkoutId = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> total = const PatchValue.unchanged(),
    PatchValue<String> status = const PatchValue.unchanged(),
    PatchValue<DateTime> placedAt = const PatchValue.unchanged(),
  }) : orderId = orderId,
       checkoutId = checkoutId,
       total = total,
       status = status,
       placedAt = placedAt;

  final PatchValue<String> orderId;

  final PatchValue<String> checkoutId;

  final PatchValue<ZfaMoney> total;

  final PatchValue<String> status;

  final PatchValue<DateTime> placedAt;

  OrderPatch withOrderId(String value) {
    return OrderPatch(
      orderId: PatchValue.set(value),
      checkoutId: this.checkoutId,
      total: this.total,
      status: this.status,
      placedAt: this.placedAt,
    );
  }

  OrderPatch withCheckoutId(String value) {
    return OrderPatch(
      orderId: this.orderId,
      checkoutId: PatchValue.set(value),
      total: this.total,
      status: this.status,
      placedAt: this.placedAt,
    );
  }

  OrderPatch withTotal(ZfaMoney value) {
    return OrderPatch(
      orderId: this.orderId,
      checkoutId: this.checkoutId,
      total: PatchValue.set(value),
      status: this.status,
      placedAt: this.placedAt,
    );
  }

  OrderPatch withStatus(String value) {
    return OrderPatch(
      orderId: this.orderId,
      checkoutId: this.checkoutId,
      total: this.total,
      status: PatchValue.set(value),
      placedAt: this.placedAt,
    );
  }

  OrderPatch withPlacedAt(DateTime value) {
    return OrderPatch(
      orderId: this.orderId,
      checkoutId: this.checkoutId,
      total: this.total,
      status: this.status,
      placedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return orderId.isUnchanged &&
        checkoutId.isUnchanged &&
        total.isUnchanged &&
        status.isUnchanged &&
        placedAt.isUnchanged;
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
            ? Order.orderIdPointer
            : '${Order.orderIdPointer}$pointer',
      );
    }
    for (final pointer in this.checkoutId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.checkoutIdPointer
            : '${Order.checkoutIdPointer}$pointer',
      );
    }
    for (final pointer in this.total.changedPaths) {
      paths.add(
        pointer.isEmpty ? Order.totalPointer : '${Order.totalPointer}$pointer',
      );
    }
    for (final pointer in this.status.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.statusPointer
            : '${Order.statusPointer}$pointer',
      );
    }
    for (final pointer in this.placedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Order.placedAtPointer
            : '${Order.placedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Order apply(covariant Order target) {
    if (isEmpty) return target;
    return target.copyWith(
      orderId: this.orderId.isUnchanged
          ? target.orderId
          : this.orderId.valueOrNull,
      checkoutId: this.checkoutId.isUnchanged
          ? target.checkoutId
          : this.checkoutId.valueOrNull,
      total: this.total.isUnchanged ? target.total : this.total.valueOrNull,
      status: this.status.isUnchanged ? target.status : this.status.valueOrNull,
      placedAt: this.placedAt.isUnchanged
          ? target.placedAt
          : this.placedAt.valueOrNull,
    );
  }

  @override
  OrderPatch compose(ZorphyPatch<Order> next) {
    if (next.isEmpty) return this;
    if (next is! OrderPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'OrderPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return OrderPatch(
      orderId: next.orderId.isUnchanged ? this.orderId : next.orderId,
      checkoutId: next.checkoutId.isUnchanged
          ? this.checkoutId
          : next.checkoutId,
      total: next.total.isUnchanged ? this.total : next.total,
      status: next.status.isUnchanged ? this.status : next.status,
      placedAt: next.placedAt.isUnchanged ? this.placedAt : next.placedAt,
    );
  }

  @override
  OrderPatch invert(Order before) {
    return OrderPatch(
      orderId: this.orderId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.orderId),
      checkoutId: this.checkoutId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.checkoutId),
      total: this.total.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.total),
      status: this.status.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.status),
      placedAt: this.placedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.placedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.orderId.isSet) wire['orderId'] = this.orderId.valueOrNull;
    if (this.checkoutId.isSet) wire['checkoutId'] = this.checkoutId.valueOrNull;
    if (this.total.isSet) wire['total'] = this.total.valueOrNull?.toWire();
    if (this.status.isSet) wire['status'] = this.status.valueOrNull;
    if (this.placedAt.isSet)
      wire['placedAt'] = this.placedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Order',
      'patchKind': 'Order',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static OrderPatch diff(Order previous, Order next) {
    if (identical(previous, next)) return OrderPatch();
    final patch_orderId = previous.orderId != next.orderId
        ? PatchValue<String>.set(next.orderId)
        : const PatchValue<String>.unchanged();
    final patch_checkoutId = previous.checkoutId != next.checkoutId
        ? PatchValue<String>.set(next.checkoutId)
        : const PatchValue<String>.unchanged();
    final patch_total = previous.total != next.total
        ? PatchValue<ZfaMoney>.set(next.total)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_status = previous.status != next.status
        ? PatchValue<String>.set(next.status)
        : const PatchValue<String>.unchanged();
    final patch_placedAt = previous.placedAt != next.placedAt
        ? PatchValue<DateTime>.set(next.placedAt)
        : const PatchValue<DateTime>.unchanged();
    return OrderPatch(
      orderId: patch_orderId,
      checkoutId: patch_checkoutId,
      total: patch_total,
      status: patch_status,
      placedAt: patch_placedAt,
    );
  }

  static ZorphyBoundaryResult<OrderPatch> fromWire(Map<String, Object?> raw) {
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
    PatchValue<String>? checkoutIdValue;
    if (ops != null && ops.containsKey('checkoutId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['checkoutId'],
        '$prefix/checkoutId',
        violations,
      );
      checkoutIdValue = (() {
        final checkoutIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/checkoutId',
          violations,
        );
        return checkoutIdDecoded == null
            ? null
            : PatchValue<String>.set(checkoutIdDecoded);
      })();
    }
    PatchValue<ZfaMoney>? totalValue;
    if (ops != null && ops.containsKey('total')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['total'],
        '$prefix/total',
        violations,
      );
      totalValue = (() {
        final totalDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/total',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(map).fold<ZfaMoney?>((decoded) => decoded, (
                  error,
                ) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/total'),
                  );
                  return null;
                });
        })();
        return totalDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(totalDecoded);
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
    PatchValue<DateTime>? placedAtValue;
    if (ops != null && ops.containsKey('placedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['placedAt'],
        '$prefix/placedAt',
        violations,
      );
      placedAtValue = (() {
        final placedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/placedAt',
          violations,
        );
        return placedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(placedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<OrderPatch>(
        targetType: 'OrderPatch',
        violations: violations,
      );
    }
    return BoundaryOk<OrderPatch>(
      OrderPatch(
        orderId: orderIdValue ?? const PatchValue<String>.unchanged(),
        checkoutId: checkoutIdValue ?? const PatchValue<String>.unchanged(),
        total: totalValue ?? const PatchValue<ZfaMoney>.unchanged(),
        status: statusValue ?? const PatchValue<String>.unchanged(),
        placedAt: placedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class OrderMockData {
  OrderMockData._();

  static Order single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'OrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Order.fromTrusted(
      orderId: 'orderid-${seed}',
      checkoutId: 'checkoutid-${seed}',
      total: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      status: 'status-${seed}',
      placedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 328)),
    );
  }

  static Order? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Order> list({int count = 10}) {
    return List<Order>.generate(count, (index) => single(seed: index));
  }

  static OrderPatch samplePatch() {
    var patch = OrderPatch();
    patch = patch.withOrderId('orderid-${0}');
    patch = patch.withCheckoutId('checkoutid-${0}');
    patch = patch.withStatus('status-${0}');
    patch = patch.withPlacedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 328)),
    );
    return patch;
  }
}

class OrderWireFixtures {
  OrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return OrderMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderId'));
    maps.add(Map<String, Object?>.of(base)..['orderId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('checkoutId'));
    maps.add(Map<String, Object?>.of(base)..['checkoutId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('total'));
    maps.add(Map<String, Object?>.of(base)..remove('status'));
    maps.add(Map<String, Object?>.of(base)..['status'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('placedAt'));
    maps.add(Map<String, Object?>.of(base)..['placedAt'] = 'not-a-datetime');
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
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

/// Typed lenses over [Order] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Order.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderLenses {
  const OrderLenses();

  ZorphyLens<Order, String> get orderId => const ZorphyLens<Order, String>(
    path: Order.orderIdPointer,
    get: _getOrderId,
    set: _setOrderId,
  );

  static String _getOrderId(Order root) => root.orderId;

  static Order _setOrderId(Order root, String value) =>
      root.copyWith(orderId: value);

  ZorphyLens<Order, String> get checkoutId => const ZorphyLens<Order, String>(
    path: Order.checkoutIdPointer,
    get: _getCheckoutId,
    set: _setCheckoutId,
  );

  static String _getCheckoutId(Order root) => root.checkoutId;

  static Order _setCheckoutId(Order root, String value) =>
      root.copyWith(checkoutId: value);

  ZorphyLens<Order, ZfaMoney> get total => const ZorphyLens<Order, ZfaMoney>(
    path: Order.totalPointer,
    get: _getTotal,
    set: _setTotal,
  );

  static ZfaMoney _getTotal(Order root) => root.total;

  static Order _setTotal(Order root, ZfaMoney value) =>
      root.copyWith(total: value);

  ZorphyLens<Order, String> get status => const ZorphyLens<Order, String>(
    path: Order.statusPointer,
    get: _getStatus,
    set: _setStatus,
  );

  static String _getStatus(Order root) => root.status;

  static Order _setStatus(Order root, String value) =>
      root.copyWith(status: value);

  ZorphyLens<Order, DateTime> get placedAt => const ZorphyLens<Order, DateTime>(
    path: Order.placedAtPointer,
    get: _getPlacedAt,
    set: _setPlacedAt,
  );

  static DateTime _getPlacedAt(Order root) => root.placedAt;

  static Order _setPlacedAt(Order root, DateTime value) =>
      root.copyWith(placedAt: value);
}

/// Typed field descriptors over [Order] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderFields.all`.
abstract final class OrderFields {
  static const ZorphyField<Order, String> orderId = ZorphyField<Order, String>(
    name: 'orderId',
    jsonKey: 'orderId',
    pointer: Order.orderIdPointer,
    get: _getOrderId,
    set: _setOrderId,
  );

  static const ZorphyField<Order, String> checkoutId =
      ZorphyField<Order, String>(
        name: 'checkoutId',
        jsonKey: 'checkoutId',
        pointer: Order.checkoutIdPointer,
        get: _getCheckoutId,
        set: _setCheckoutId,
      );

  static const ZorphyField<Order, ZfaMoney> total =
      ZorphyField<Order, ZfaMoney>(
        name: 'total',
        jsonKey: 'total',
        pointer: Order.totalPointer,
        get: _getTotal,
        set: _setTotal,
      );

  static const ZorphyField<Order, String> status = ZorphyField<Order, String>(
    name: 'status',
    jsonKey: 'status',
    pointer: Order.statusPointer,
    get: _getStatus,
    set: _setStatus,
  );

  static const ZorphyField<Order, DateTime> placedAt =
      ZorphyField<Order, DateTime>(
        name: 'placedAt',
        jsonKey: 'placedAt',
        pointer: Order.placedAtPointer,
        get: _getPlacedAt,
        set: _setPlacedAt,
      );

  static final List<ZorphyField<Order, Object?>> all = List.unmodifiable([
    orderId.asObject,
    checkoutId.asObject,
    total.asObject,
    status.asObject,
    placedAt.asObject,
  ]);

  static String _getOrderId(Order root) => root.orderId;

  static Order _setOrderId(Order root, String value) =>
      root.copyWith(orderId: value);

  static String _getCheckoutId(Order root) => root.checkoutId;

  static Order _setCheckoutId(Order root, String value) =>
      root.copyWith(checkoutId: value);

  static ZfaMoney _getTotal(Order root) => root.total;

  static Order _setTotal(Order root, ZfaMoney value) =>
      root.copyWith(total: value);

  static String _getStatus(Order root) => root.status;

  static Order _setStatus(Order root, String value) =>
      root.copyWith(status: value);

  static DateTime _getPlacedAt(Order root) => root.placedAt;

  static Order _setPlacedAt(Order root, DateTime value) =>
      root.copyWith(placedAt: value);
}

/// The reflection-free descriptor for [Order] (issue #251).
final class _OrderDescriptor
    implements
        ZorphySingleKeyDescriptor<Order>,
        ZorphyPatchWireDecodable<Order>,
        ZorphyKeyMapDigestible<Order>,
        ZorphySingleKeyDigestible<Order> {
  const _OrderDescriptor._();

  String get typeName {
    return 'Order';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<Order, Object?>> get principalKeyFields {
    return [
      Field<Order, Object?>(
        'orderId',
        (entity) => entity.orderId,
        (entity, value) => entity.copyWith(orderId: value as String),
      ),
    ];
  }

  Field<Order, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Order entity) {
    return <String, Object?>{'orderId': entity.orderId};
  }

  ZorphyBoundaryResult<void> validateKey(Order entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Order',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Order entity) {
    return _keySegment('orderId', entity.orderId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'orderId', 'expected String');
    }
    return _keySegment('orderId', key);
  }

  Object? keyComponent(Order entity, String field) {
    switch (field) {
      case 'orderId':
        return entity.orderId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['orderId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Order.orderIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Order',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<Order, Object?>> get fields {
    return [
      Field<Order, Object?>(
        'orderId',
        (entity) => entity.orderId,
        (entity, value) => entity.copyWith(orderId: value as String),
      ),
      Field<Order, Object?>(
        'checkoutId',
        (entity) => entity.checkoutId,
        (entity, value) => entity.copyWith(checkoutId: value as String),
      ),
      Field<Order, Object?>(
        'total',
        (entity) => entity.total,
        (entity, value) => entity.copyWith(total: value as ZfaMoney),
      ),
      Field<Order, Object?>(
        'status',
        (entity) => entity.status,
        (entity, value) => entity.copyWith(status: value as String),
      ),
      Field<Order, Object?>(
        'placedAt',
        (entity) => entity.placedAt,
        (entity, value) => entity.copyWith(placedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Order>> get indexes {
    return const <ZorphyIndex<Order>>[];
  }

  ZorphyPatch<Order> diff(Order previous, Order next) {
    return OrderPatch.diff(previous, next);
  }

  Order applyPatch(Order entity, ZorphyPatch<Order> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Order entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Order> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Order.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Order>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return OrderPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Order>>>(
          (value) => BoundaryOk<ZorphyPatch<Order>>(value),
          (error) => BoundaryErr<ZorphyPatch<Order>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('orderId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Order entity) {
    return entity.orderId;
  }

  Field<Order, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(ZorphyPatch<Order> a, ZorphyPatch<Order> b) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<Order> composePatches(
    ZorphyPatch<Order> base,
    ZorphyPatch<Order> next,
  ) {
    return base.compose(next);
  }
}
