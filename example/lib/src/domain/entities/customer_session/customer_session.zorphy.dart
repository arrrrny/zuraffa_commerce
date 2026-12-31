// dart format width=80
part of 'customer_session.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CustomerSession
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const CustomerSession.fromTrusted({
    required this.customerSessionId,
    this.customerId,
    required this.activeTenantId,
    required this.restoreToken,
    this.signedInAt,
  });

  final String customerSessionId;

  final String? customerId;

  final String activeTenantId;

  final String restoreToken;

  final DateTime? signedInAt;

  static const CustomerSessionLenses lenses = CustomerSessionLenses();

  static const ZorphySingleKeyDescriptor<CustomerSession> descriptor =
      _CustomerSessionDescriptor._();

  static const String customerSessionIdPointer = '/customerSessionId';

  static const String customerIdPointer = '/customerId';

  static const String activeTenantIdPointer = '/activeTenantId';

  static const String restoreTokenPointer = '/restoreToken';

  static const String signedInAtPointer = '/signedInAt';

  CustomerSessionCopyWith get copyWith => _CustomerSessionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerSession &&
        this.customerSessionId == other.customerSessionId &&
        this.customerId == other.customerId &&
        this.activeTenantId == other.activeTenantId &&
        this.restoreToken == other.restoreToken &&
        this.signedInAt == other.signedInAt;
  }

  @override
  int get hashCode => Object.hashAll([
    customerSessionId,
    customerId,
    activeTenantId,
    restoreToken,
    signedInAt,
  ]);

  @override
  String toString() =>
      'CustomerSession(customerSessionId: ${customerSessionId}, customerId: ${customerId}, activeTenantId: ${activeTenantId}, restoreToken: ${restoreToken}, signedInAt: ${signedInAt})';

  String get principalKey => customerSessionId;

  static ZorphyBoundaryResult<CustomerSession> fromWire(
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
      return BoundaryErr<CustomerSession>(
        targetType: 'CustomerSession',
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
          'customerSessionId',
          'customerId',
          'activeTenantId',
          'restoreToken',
          'signedInAt',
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
    final Object? raw_customerSessionId = rawMap['customerSessionId'];
    final String? _customerSessionId = _boundaryAs<String>(
      raw_customerSessionId,
      customerSessionIdPointer,
      violations,
    );
    final Object? raw_customerId = rawMap['customerId'];
    String? _customerId;
    if (raw_customerId != null) {
      _customerId = _boundaryAs<String>(
        raw_customerId,
        customerIdPointer,
        violations,
      );
    }
    final Object? raw_activeTenantId = rawMap['activeTenantId'];
    final String? _activeTenantId = _boundaryAs<String>(
      raw_activeTenantId,
      activeTenantIdPointer,
      violations,
    );
    final Object? raw_restoreToken = rawMap['restoreToken'];
    final String? _restoreToken = _boundaryAs<String>(
      raw_restoreToken,
      restoreTokenPointer,
      violations,
    );
    final Object? raw_signedInAt = rawMap['signedInAt'];
    DateTime? _signedInAt;
    if (raw_signedInAt != null) {
      _signedInAt = _boundaryDateTime(
        raw_signedInAt,
        signedInAtPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerSession>(
        targetType: 'CustomerSession',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerSession>(
      CustomerSession.fromTrusted(
        customerSessionId: _customerSessionId!,
        customerId: _customerId,
        activeTenantId: _activeTenantId!,
        restoreToken: _restoreToken!,
        signedInAt: _signedInAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomerSession',
      );
    }
    final map = <String, Object?>{};
    map['customerSessionId'] = this.customerSessionId;
    final _customerId = this.customerId;
    if (_customerId != null) {
      map['customerId'] = _customerId;
    }
    map['activeTenantId'] = this.activeTenantId;
    map['restoreToken'] = this.restoreToken;
    final _signedInAt = this.signedInAt;
    if (_signedInAt != null) {
      map['signedInAt'] = _signedInAt.toIso8601String();
    }
    return map;
  }

  static ZorphyBoundaryResult<CustomerSession> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerSession.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomerSession].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomerSession, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      customerSessionIdPointer => ZorphyLens<CustomerSession, Object?>(
        path: customerSessionIdPointer,
        get: (root) => root.customerSessionId,
        set: (root, value) => root.copyWith(customerSessionId: value as String),
      ),
      customerIdPointer => ZorphyLens<CustomerSession, Object?>(
        path: customerIdPointer,
        get: (root) => root.customerId,
        set: (root, value) => root.copyWith(customerId: value as String?),
      ),
      activeTenantIdPointer => ZorphyLens<CustomerSession, Object?>(
        path: activeTenantIdPointer,
        get: (root) => root.activeTenantId,
        set: (root, value) => root.copyWith(activeTenantId: value as String),
      ),
      restoreTokenPointer => ZorphyLens<CustomerSession, Object?>(
        path: restoreTokenPointer,
        get: (root) => root.restoreToken,
        set: (root, value) => root.copyWith(restoreToken: value as String),
      ),
      signedInAtPointer => ZorphyLens<CustomerSession, Object?>(
        path: signedInAtPointer,
        get: (root) => root.signedInAt,
        set: (root, value) => root.copyWith(signedInAt: value as DateTime?),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomerSessionCopyWith {
  CustomerSession call({
    String? customerSessionId,
    Object? customerId = _sentinel,
    String? activeTenantId,
    String? restoreToken,
    Object? signedInAt = _sentinel,
  });
}

final class _CustomerSessionCopyWith implements CustomerSessionCopyWith {
  const _CustomerSessionCopyWith(this._value);

  final CustomerSession _value;

  @override
  CustomerSession call({
    Object? customerSessionId,
    Object? customerId = _sentinel,
    Object? activeTenantId,
    Object? restoreToken,
    Object? signedInAt = _sentinel,
  }) {
    _value;
    return CustomerSession.fromTrusted(
      customerSessionId: customerSessionId == null
          ? _value.customerSessionId
          : customerSessionId as String,
      customerId: _zorphyCopyWithIdentical(customerId, _sentinel)
          ? _value.customerId
          : customerId as String?,
      activeTenantId: activeTenantId == null
          ? _value.activeTenantId
          : activeTenantId as String,
      restoreToken: restoreToken == null
          ? _value.restoreToken
          : restoreToken as String,
      signedInAt: _zorphyCopyWithIdentical(signedInAt, _sentinel)
          ? _value.signedInAt
          : signedInAt as DateTime?,
    );
  }
}

final class CustomerSessionPatch implements ZorphyPatch<CustomerSession> {
  CustomerSessionPatch({
    PatchValue<String> customerSessionId = const PatchValue.unchanged(),
    PatchValue<String?> customerId = const PatchValue.unchanged(),
    PatchValue<String> activeTenantId = const PatchValue.unchanged(),
    PatchValue<String> restoreToken = const PatchValue.unchanged(),
    PatchValue<DateTime?> signedInAt = const PatchValue.unchanged(),
  }) : customerSessionId = customerSessionId,
       customerId = customerId,
       activeTenantId = activeTenantId,
       restoreToken = restoreToken,
       signedInAt = signedInAt;

  final PatchValue<String> customerSessionId;

  final PatchValue<String?> customerId;

  final PatchValue<String> activeTenantId;

  final PatchValue<String> restoreToken;

  final PatchValue<DateTime?> signedInAt;

  CustomerSessionPatch withCustomerSessionId(String value) {
    return CustomerSessionPatch(
      customerSessionId: PatchValue.set(value),
      customerId: this.customerId,
      activeTenantId: this.activeTenantId,
      restoreToken: this.restoreToken,
      signedInAt: this.signedInAt,
    );
  }

  CustomerSessionPatch withCustomerId(String? value) {
    return CustomerSessionPatch(
      customerSessionId: this.customerSessionId,
      customerId: PatchValue.set(value),
      activeTenantId: this.activeTenantId,
      restoreToken: this.restoreToken,
      signedInAt: this.signedInAt,
    );
  }

  CustomerSessionPatch withActiveTenantId(String value) {
    return CustomerSessionPatch(
      customerSessionId: this.customerSessionId,
      customerId: this.customerId,
      activeTenantId: PatchValue.set(value),
      restoreToken: this.restoreToken,
      signedInAt: this.signedInAt,
    );
  }

  CustomerSessionPatch withRestoreToken(String value) {
    return CustomerSessionPatch(
      customerSessionId: this.customerSessionId,
      customerId: this.customerId,
      activeTenantId: this.activeTenantId,
      restoreToken: PatchValue.set(value),
      signedInAt: this.signedInAt,
    );
  }

  CustomerSessionPatch withSignedInAt(DateTime? value) {
    return CustomerSessionPatch(
      customerSessionId: this.customerSessionId,
      customerId: this.customerId,
      activeTenantId: this.activeTenantId,
      restoreToken: this.restoreToken,
      signedInAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return customerSessionId.isUnchanged &&
        customerId.isUnchanged &&
        activeTenantId.isUnchanged &&
        restoreToken.isUnchanged &&
        signedInAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.customerSessionId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerSession.customerSessionIdPointer
            : '${CustomerSession.customerSessionIdPointer}$pointer',
      );
    }
    for (final pointer in this.customerId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerSession.customerIdPointer
            : '${CustomerSession.customerIdPointer}$pointer',
      );
    }
    for (final pointer in this.activeTenantId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerSession.activeTenantIdPointer
            : '${CustomerSession.activeTenantIdPointer}$pointer',
      );
    }
    for (final pointer in this.restoreToken.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerSession.restoreTokenPointer
            : '${CustomerSession.restoreTokenPointer}$pointer',
      );
    }
    for (final pointer in this.signedInAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerSession.signedInAtPointer
            : '${CustomerSession.signedInAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CustomerSession apply(covariant CustomerSession target) {
    if (isEmpty) return target;
    return target.copyWith(
      customerSessionId: this.customerSessionId.isUnchanged
          ? target.customerSessionId
          : this.customerSessionId.valueOrNull,
      customerId: this.customerId.isUnchanged
          ? target.customerId
          : this.customerId.valueOrNull,
      activeTenantId: this.activeTenantId.isUnchanged
          ? target.activeTenantId
          : this.activeTenantId.valueOrNull,
      restoreToken: this.restoreToken.isUnchanged
          ? target.restoreToken
          : this.restoreToken.valueOrNull,
      signedInAt: this.signedInAt.isUnchanged
          ? target.signedInAt
          : this.signedInAt.valueOrNull,
    );
  }

  @override
  CustomerSessionPatch compose(ZorphyPatch<CustomerSession> next) {
    if (next.isEmpty) return this;
    if (next is! CustomerSessionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CustomerSessionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CustomerSessionPatch(
      customerSessionId: next.customerSessionId.isUnchanged
          ? this.customerSessionId
          : next.customerSessionId,
      customerId: next.customerId.isUnchanged
          ? this.customerId
          : next.customerId,
      activeTenantId: next.activeTenantId.isUnchanged
          ? this.activeTenantId
          : next.activeTenantId,
      restoreToken: next.restoreToken.isUnchanged
          ? this.restoreToken
          : next.restoreToken,
      signedInAt: next.signedInAt.isUnchanged
          ? this.signedInAt
          : next.signedInAt,
    );
  }

  @override
  CustomerSessionPatch invert(CustomerSession before) {
    return CustomerSessionPatch(
      customerSessionId: this.customerSessionId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customerSessionId),
      customerId: this.customerId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customerId),
      activeTenantId: this.activeTenantId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.activeTenantId),
      restoreToken: this.restoreToken.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.restoreToken),
      signedInAt: this.signedInAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.signedInAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.customerSessionId.isSet)
      wire['customerSessionId'] = this.customerSessionId.valueOrNull;
    if (this.customerId.isSet) wire['customerId'] = this.customerId.valueOrNull;
    if (this.activeTenantId.isSet)
      wire['activeTenantId'] = this.activeTenantId.valueOrNull;
    if (this.restoreToken.isSet)
      wire['restoreToken'] = this.restoreToken.valueOrNull;
    if (this.signedInAt.isSet)
      wire['signedInAt'] = this.signedInAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CustomerSession',
      'patchKind': 'CustomerSession',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CustomerSessionPatch diff(
    CustomerSession previous,
    CustomerSession next,
  ) {
    if (identical(previous, next)) return CustomerSessionPatch();
    final patch_customerSessionId =
        previous.customerSessionId != next.customerSessionId
        ? PatchValue<String>.set(next.customerSessionId)
        : const PatchValue<String>.unchanged();
    final patch_customerId = previous.customerId != next.customerId
        ? PatchValue<String?>.set(next.customerId)
        : const PatchValue<String?>.unchanged();
    final patch_activeTenantId = previous.activeTenantId != next.activeTenantId
        ? PatchValue<String>.set(next.activeTenantId)
        : const PatchValue<String>.unchanged();
    final patch_restoreToken = previous.restoreToken != next.restoreToken
        ? PatchValue<String>.set(next.restoreToken)
        : const PatchValue<String>.unchanged();
    final patch_signedInAt = previous.signedInAt != next.signedInAt
        ? PatchValue<DateTime?>.set(next.signedInAt)
        : const PatchValue<DateTime?>.unchanged();
    return CustomerSessionPatch(
      customerSessionId: patch_customerSessionId,
      customerId: patch_customerId,
      activeTenantId: patch_activeTenantId,
      restoreToken: patch_restoreToken,
      signedInAt: patch_signedInAt,
    );
  }

  static ZorphyBoundaryResult<CustomerSessionPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? customerSessionIdValue;
    if (ops != null && ops.containsKey('customerSessionId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customerSessionId'],
        '$prefix/customerSessionId',
        violations,
      );
      customerSessionIdValue = (() {
        final customerSessionIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/customerSessionId',
          violations,
        );
        return customerSessionIdDecoded == null
            ? null
            : PatchValue<String>.set(customerSessionIdDecoded);
      })();
    }
    PatchValue<String?>? customerIdValue;
    if (ops != null && ops.containsKey('customerId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customerId'],
        '$prefix/customerId',
        violations,
      );
      customerIdValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final customerIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/customerId',
          violations,
        );
        return customerIdDecoded == null
            ? null
            : PatchValue<String?>.set(customerIdDecoded);
      })();
    }
    PatchValue<String>? activeTenantIdValue;
    if (ops != null && ops.containsKey('activeTenantId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['activeTenantId'],
        '$prefix/activeTenantId',
        violations,
      );
      activeTenantIdValue = (() {
        final activeTenantIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/activeTenantId',
          violations,
        );
        return activeTenantIdDecoded == null
            ? null
            : PatchValue<String>.set(activeTenantIdDecoded);
      })();
    }
    PatchValue<String>? restoreTokenValue;
    if (ops != null && ops.containsKey('restoreToken')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['restoreToken'],
        '$prefix/restoreToken',
        violations,
      );
      restoreTokenValue = (() {
        final restoreTokenDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/restoreToken',
          violations,
        );
        return restoreTokenDecoded == null
            ? null
            : PatchValue<String>.set(restoreTokenDecoded);
      })();
    }
    PatchValue<DateTime?>? signedInAtValue;
    if (ops != null && ops.containsKey('signedInAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['signedInAt'],
        '$prefix/signedInAt',
        violations,
      );
      signedInAtValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final signedInAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/signedInAt',
          violations,
        );
        return signedInAtDecoded == null
            ? null
            : PatchValue<DateTime?>.set(signedInAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerSessionPatch>(
        targetType: 'CustomerSessionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerSessionPatch>(
      CustomerSessionPatch(
        customerSessionId:
            customerSessionIdValue ?? const PatchValue<String>.unchanged(),
        customerId: customerIdValue ?? const PatchValue<String?>.unchanged(),
        activeTenantId:
            activeTenantIdValue ?? const PatchValue<String>.unchanged(),
        restoreToken: restoreTokenValue ?? const PatchValue<String>.unchanged(),
        signedInAt: signedInAtValue ?? const PatchValue<DateTime?>.unchanged(),
      ),
    );
  }
}

class CustomerSessionMockData {
  CustomerSessionMockData._();

  static CustomerSession single({int seed = 0, int depth = 0}) {
    return CustomerSession.fromTrusted(
      customerSessionId: 'customersessionid-${seed}',
      customerId: 'customerid-${seed}',
      activeTenantId: 'activetenantid-${seed}',
      restoreToken: 'restoretoken-${seed}',
      signedInAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 748)),
    );
  }

  static CustomerSession? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomerSession> list({int count = 10}) {
    return List<CustomerSession>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static CustomerSessionPatch samplePatch() {
    var patch = CustomerSessionPatch();
    patch = patch.withCustomerSessionId('customersessionid-${0}');
    patch = patch.withCustomerId('customerid-${0}');
    patch = patch.withActiveTenantId('activetenantid-${0}');
    patch = patch.withRestoreToken('restoretoken-${0}');
    patch = patch.withSignedInAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 748)),
    );
    return patch;
  }
}

class CustomerSessionWireFixtures {
  CustomerSessionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomerSessionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('customerSessionId'));
    maps.add(Map<String, Object?>.of(base)..['customerSessionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['customerId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('activeTenantId'));
    maps.add(Map<String, Object?>.of(base)..['activeTenantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('restoreToken'));
    maps.add(Map<String, Object?>.of(base)..['restoreToken'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['signedInAt'] = 'not-a-datetime');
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

/// Typed lenses over [CustomerSession] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomerSession.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomerSessionLenses {
  const CustomerSessionLenses();

  ZorphyLens<CustomerSession, String> get customerSessionId =>
      const ZorphyLens<CustomerSession, String>(
        path: CustomerSession.customerSessionIdPointer,
        get: _getCustomerSessionId,
        set: _setCustomerSessionId,
      );

  static String _getCustomerSessionId(CustomerSession root) =>
      root.customerSessionId;

  static CustomerSession _setCustomerSessionId(
    CustomerSession root,
    String value,
  ) => root.copyWith(customerSessionId: value);

  ZorphyLens<CustomerSession, String?> get customerId =>
      const ZorphyLens<CustomerSession, String?>(
        path: CustomerSession.customerIdPointer,
        get: _getCustomerId,
        set: _setCustomerId,
      );

  static String? _getCustomerId(CustomerSession root) => root.customerId;

  static CustomerSession _setCustomerId(CustomerSession root, String? value) =>
      root.copyWith(customerId: value);

  ZorphyLens<CustomerSession, String> get activeTenantId =>
      const ZorphyLens<CustomerSession, String>(
        path: CustomerSession.activeTenantIdPointer,
        get: _getActiveTenantId,
        set: _setActiveTenantId,
      );

  static String _getActiveTenantId(CustomerSession root) => root.activeTenantId;

  static CustomerSession _setActiveTenantId(
    CustomerSession root,
    String value,
  ) => root.copyWith(activeTenantId: value);

  ZorphyLens<CustomerSession, String> get restoreToken =>
      const ZorphyLens<CustomerSession, String>(
        path: CustomerSession.restoreTokenPointer,
        get: _getRestoreToken,
        set: _setRestoreToken,
      );

  static String _getRestoreToken(CustomerSession root) => root.restoreToken;

  static CustomerSession _setRestoreToken(CustomerSession root, String value) =>
      root.copyWith(restoreToken: value);

  ZorphyLens<CustomerSession, DateTime?> get signedInAt =>
      const ZorphyLens<CustomerSession, DateTime?>(
        path: CustomerSession.signedInAtPointer,
        get: _getSignedInAt,
        set: _setSignedInAt,
      );

  static DateTime? _getSignedInAt(CustomerSession root) => root.signedInAt;

  static CustomerSession _setSignedInAt(
    CustomerSession root,
    DateTime? value,
  ) => root.copyWith(signedInAt: value);
}

/// Typed field descriptors over [CustomerSession] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomerSessionFields.all`.
abstract final class CustomerSessionFields {
  static const ZorphyField<CustomerSession, String> customerSessionId =
      ZorphyField<CustomerSession, String>(
        name: 'customerSessionId',
        jsonKey: 'customerSessionId',
        pointer: CustomerSession.customerSessionIdPointer,
        get: _getCustomerSessionId,
        set: _setCustomerSessionId,
      );

  static const ZorphyField<CustomerSession, String?> customerId =
      ZorphyField<CustomerSession, String?>(
        name: 'customerId',
        jsonKey: 'customerId',
        pointer: CustomerSession.customerIdPointer,
        get: _getCustomerId,
        set: _setCustomerId,
      );

  static const ZorphyField<CustomerSession, String> activeTenantId =
      ZorphyField<CustomerSession, String>(
        name: 'activeTenantId',
        jsonKey: 'activeTenantId',
        pointer: CustomerSession.activeTenantIdPointer,
        get: _getActiveTenantId,
        set: _setActiveTenantId,
      );

  static const ZorphyField<CustomerSession, String> restoreToken =
      ZorphyField<CustomerSession, String>(
        name: 'restoreToken',
        jsonKey: 'restoreToken',
        pointer: CustomerSession.restoreTokenPointer,
        get: _getRestoreToken,
        set: _setRestoreToken,
      );

  static const ZorphyField<CustomerSession, DateTime?> signedInAt =
      ZorphyField<CustomerSession, DateTime?>(
        name: 'signedInAt',
        jsonKey: 'signedInAt',
        pointer: CustomerSession.signedInAtPointer,
        get: _getSignedInAt,
        set: _setSignedInAt,
      );

  static final List<ZorphyField<CustomerSession, Object?>> all =
      List.unmodifiable([
        customerSessionId.asObject,
        customerId.asObject,
        activeTenantId.asObject,
        restoreToken.asObject,
        signedInAt.asObject,
      ]);

  static String _getCustomerSessionId(CustomerSession root) =>
      root.customerSessionId;

  static CustomerSession _setCustomerSessionId(
    CustomerSession root,
    String value,
  ) => root.copyWith(customerSessionId: value);

  static String? _getCustomerId(CustomerSession root) => root.customerId;

  static CustomerSession _setCustomerId(CustomerSession root, String? value) =>
      root.copyWith(customerId: value);

  static String _getActiveTenantId(CustomerSession root) => root.activeTenantId;

  static CustomerSession _setActiveTenantId(
    CustomerSession root,
    String value,
  ) => root.copyWith(activeTenantId: value);

  static String _getRestoreToken(CustomerSession root) => root.restoreToken;

  static CustomerSession _setRestoreToken(CustomerSession root, String value) =>
      root.copyWith(restoreToken: value);

  static DateTime? _getSignedInAt(CustomerSession root) => root.signedInAt;

  static CustomerSession _setSignedInAt(
    CustomerSession root,
    DateTime? value,
  ) => root.copyWith(signedInAt: value);
}

/// The reflection-free descriptor for [CustomerSession] (issue #251).
final class _CustomerSessionDescriptor
    implements
        ZorphySingleKeyDescriptor<CustomerSession>,
        ZorphyPatchWireDecodable<CustomerSession>,
        ZorphyKeyMapDigestible<CustomerSession>,
        ZorphySingleKeyDigestible<CustomerSession> {
  const _CustomerSessionDescriptor._();

  String get typeName {
    return 'CustomerSession';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<CustomerSession, Object?>> get principalKeyFields {
    return [
      Field<CustomerSession, Object?>(
        'customerSessionId',
        (entity) => entity.customerSessionId,
        (entity, value) => entity.copyWith(customerSessionId: value as String),
      ),
    ];
  }

  Field<CustomerSession, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(CustomerSession entity) {
    return <String, Object?>{'customerSessionId': entity.customerSessionId};
  }

  ZorphyBoundaryResult<void> validateKey(CustomerSession entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CustomerSession',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CustomerSession entity) {
    return _keySegment('customerSessionId', entity.customerSessionId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'customerSessionId', 'expected String');
    }
    return _keySegment('customerSessionId', key);
  }

  Object? keyComponent(CustomerSession entity, String field) {
    switch (field) {
      case 'customerSessionId':
        return entity.customerSessionId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['customerSessionId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: CustomerSession.customerSessionIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CustomerSession',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<CustomerSession, Object?>> get fields {
    return [
      Field<CustomerSession, Object?>(
        'customerSessionId',
        (entity) => entity.customerSessionId,
        (entity, value) => entity.copyWith(customerSessionId: value as String),
      ),
      Field<CustomerSession, Object?>(
        'customerId',
        (entity) => entity.customerId,
        (entity, value) => entity.copyWith(customerId: value as String?),
      ),
      Field<CustomerSession, Object?>(
        'activeTenantId',
        (entity) => entity.activeTenantId,
        (entity, value) => entity.copyWith(activeTenantId: value as String),
      ),
      Field<CustomerSession, Object?>(
        'restoreToken',
        (entity) => entity.restoreToken,
        (entity, value) => entity.copyWith(restoreToken: value as String),
      ),
      Field<CustomerSession, Object?>(
        'signedInAt',
        (entity) => entity.signedInAt,
        (entity, value) => entity.copyWith(signedInAt: value as DateTime?),
      ),
    ];
  }

  List<ZorphyIndex<CustomerSession>> get indexes {
    return const <ZorphyIndex<CustomerSession>>[];
  }

  ZorphyPatch<CustomerSession> diff(
    CustomerSession previous,
    CustomerSession next,
  ) {
    return CustomerSessionPatch.diff(previous, next);
  }

  CustomerSession applyPatch(
    CustomerSession entity,
    ZorphyPatch<CustomerSession> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CustomerSession entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomerSession> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomerSession.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CustomerSession>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CustomerSessionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CustomerSession>>>(
          (value) => BoundaryOk<ZorphyPatch<CustomerSession>>(value),
          (error) => BoundaryErr<ZorphyPatch<CustomerSession>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('customerSessionId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(CustomerSession entity) {
    return entity.customerSessionId;
  }

  Field<CustomerSession, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CustomerSession> a,
    ZorphyPatch<CustomerSession> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<CustomerSession> composePatches(
    ZorphyPatch<CustomerSession> base,
    ZorphyPatch<CustomerSession> next,
  ) {
    return base.compose(next);
  }
}
