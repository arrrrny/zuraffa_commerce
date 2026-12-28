// dart format width=80
part of 'customer_profile.dart';

// ignore_for_file: type=lint
typedef CustomerProfileKey = ({String tenantId, String customerId});

final class CustomerProfile
    implements
        ZorphyEntityBase<CustomerProfileKey>,
        ZorphyBoundedWireEncodable {
  const CustomerProfile.fromTrusted({
    required this.tenantId,
    required this.customerId,
    required this.displayName,
    required this.email,
  });

  final String tenantId;

  final String customerId;

  final String displayName;

  final String email;

  static const CustomerProfileLenses lenses = CustomerProfileLenses();

  static const ZorphyCompositeKeyDescriptor<CustomerProfile, CustomerProfileKey>
  descriptor = _CustomerProfileDescriptor._();

  static const String tenantIdPointer = '/tenantId';

  static const String customerIdPointer = '/customerId';

  static const String displayNamePointer = '/displayName';

  static const String emailPointer = '/email';

  CustomerProfileCopyWith get copyWith => _CustomerProfileCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerProfile &&
        this.tenantId == other.tenantId &&
        this.customerId == other.customerId &&
        this.displayName == other.displayName &&
        this.email == other.email;
  }

  @override
  int get hashCode =>
      Object.hashAll([tenantId, customerId, displayName, email]);

  @override
  String toString() =>
      'CustomerProfile(tenantId: ${tenantId}, customerId: ${customerId}, displayName: ${displayName}, email: ${email})';

  CustomerProfileKey get principalKey =>
      (tenantId: tenantId, customerId: customerId);

  static ZorphyBoundaryResult<CustomerProfile> fromWire(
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
      return BoundaryErr<CustomerProfile>(
        targetType: 'CustomerProfile',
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
          'tenantId',
          'customerId',
          'displayName',
          'email',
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
    final Object? raw_tenantId = rawMap['tenantId'];
    final String? _tenantId = _boundaryAs<String>(
      raw_tenantId,
      tenantIdPointer,
      violations,
    );
    final Object? raw_customerId = rawMap['customerId'];
    final String? _customerId = _boundaryAs<String>(
      raw_customerId,
      customerIdPointer,
      violations,
    );
    final Object? raw_displayName = rawMap['displayName'];
    final String? _displayName = _boundaryAs<String>(
      raw_displayName,
      displayNamePointer,
      violations,
    );
    final Object? raw_email = rawMap['email'];
    final String? _email = _boundaryAs<String>(
      raw_email,
      emailPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerProfile>(
        targetType: 'CustomerProfile',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerProfile>(
      CustomerProfile.fromTrusted(
        tenantId: _tenantId!,
        customerId: _customerId!,
        displayName: _displayName!,
        email: _email!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomerProfile',
      );
    }
    final map = <String, Object?>{};
    map['tenantId'] = this.tenantId;
    map['customerId'] = this.customerId;
    map['displayName'] = this.displayName;
    map['email'] = this.email;
    return map;
  }

  static ZorphyBoundaryResult<CustomerProfile> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerProfile.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomerProfile].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomerProfile, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      tenantIdPointer => ZorphyLens<CustomerProfile, Object?>(
        path: tenantIdPointer,
        get: (root) => root.tenantId,
        set: (root, value) => root.copyWith(tenantId: value as String),
      ),
      customerIdPointer => ZorphyLens<CustomerProfile, Object?>(
        path: customerIdPointer,
        get: (root) => root.customerId,
        set: (root, value) => root.copyWith(customerId: value as String),
      ),
      displayNamePointer => ZorphyLens<CustomerProfile, Object?>(
        path: displayNamePointer,
        get: (root) => root.displayName,
        set: (root, value) => root.copyWith(displayName: value as String),
      ),
      emailPointer => ZorphyLens<CustomerProfile, Object?>(
        path: emailPointer,
        get: (root) => root.email,
        set: (root, value) => root.copyWith(email: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomerProfileCopyWith {
  CustomerProfile call({
    String? tenantId,
    String? customerId,
    String? displayName,
    String? email,
  });
}

final class _CustomerProfileCopyWith implements CustomerProfileCopyWith {
  const _CustomerProfileCopyWith(this._value);

  final CustomerProfile _value;

  @override
  CustomerProfile call({
    Object? tenantId,
    Object? customerId,
    Object? displayName,
    Object? email,
  }) {
    _value;
    return CustomerProfile.fromTrusted(
      tenantId: tenantId == null ? _value.tenantId : tenantId as String,
      customerId: customerId == null ? _value.customerId : customerId as String,
      displayName: displayName == null
          ? _value.displayName
          : displayName as String,
      email: email == null ? _value.email : email as String,
    );
  }
}

final class CustomerProfilePatch implements ZorphyPatch<CustomerProfile> {
  CustomerProfilePatch({
    PatchValue<String> tenantId = const PatchValue.unchanged(),
    PatchValue<String> customerId = const PatchValue.unchanged(),
    PatchValue<String> displayName = const PatchValue.unchanged(),
    PatchValue<String> email = const PatchValue.unchanged(),
  }) : tenantId = tenantId,
       customerId = customerId,
       displayName = displayName,
       email = email;

  final PatchValue<String> tenantId;

  final PatchValue<String> customerId;

  final PatchValue<String> displayName;

  final PatchValue<String> email;

  CustomerProfilePatch withTenantId(String value) {
    return CustomerProfilePatch(
      tenantId: PatchValue.set(value),
      customerId: this.customerId,
      displayName: this.displayName,
      email: this.email,
    );
  }

  CustomerProfilePatch withCustomerId(String value) {
    return CustomerProfilePatch(
      tenantId: this.tenantId,
      customerId: PatchValue.set(value),
      displayName: this.displayName,
      email: this.email,
    );
  }

  CustomerProfilePatch withDisplayName(String value) {
    return CustomerProfilePatch(
      tenantId: this.tenantId,
      customerId: this.customerId,
      displayName: PatchValue.set(value),
      email: this.email,
    );
  }

  CustomerProfilePatch withEmail(String value) {
    return CustomerProfilePatch(
      tenantId: this.tenantId,
      customerId: this.customerId,
      displayName: this.displayName,
      email: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return tenantId.isUnchanged &&
        customerId.isUnchanged &&
        displayName.isUnchanged &&
        email.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.tenantId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerProfile.tenantIdPointer
            : '${CustomerProfile.tenantIdPointer}$pointer',
      );
    }
    for (final pointer in this.customerId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerProfile.customerIdPointer
            : '${CustomerProfile.customerIdPointer}$pointer',
      );
    }
    for (final pointer in this.displayName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerProfile.displayNamePointer
            : '${CustomerProfile.displayNamePointer}$pointer',
      );
    }
    for (final pointer in this.email.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CustomerProfile.emailPointer
            : '${CustomerProfile.emailPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CustomerProfile apply(covariant CustomerProfile target) {
    if (isEmpty) return target;
    return target.copyWith(
      tenantId: this.tenantId.isUnchanged
          ? target.tenantId
          : this.tenantId.valueOrNull,
      customerId: this.customerId.isUnchanged
          ? target.customerId
          : this.customerId.valueOrNull,
      displayName: this.displayName.isUnchanged
          ? target.displayName
          : this.displayName.valueOrNull,
      email: this.email.isUnchanged ? target.email : this.email.valueOrNull,
    );
  }

  @override
  CustomerProfilePatch compose(ZorphyPatch<CustomerProfile> next) {
    if (next.isEmpty) return this;
    if (next is! CustomerProfilePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CustomerProfilePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CustomerProfilePatch(
      tenantId: next.tenantId.isUnchanged ? this.tenantId : next.tenantId,
      customerId: next.customerId.isUnchanged
          ? this.customerId
          : next.customerId,
      displayName: next.displayName.isUnchanged
          ? this.displayName
          : next.displayName,
      email: next.email.isUnchanged ? this.email : next.email,
    );
  }

  @override
  CustomerProfilePatch invert(CustomerProfile before) {
    return CustomerProfilePatch(
      tenantId: this.tenantId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.tenantId),
      customerId: this.customerId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customerId),
      displayName: this.displayName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.displayName),
      email: this.email.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.email),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.tenantId.isSet) wire['tenantId'] = this.tenantId.valueOrNull;
    if (this.customerId.isSet) wire['customerId'] = this.customerId.valueOrNull;
    if (this.displayName.isSet)
      wire['displayName'] = this.displayName.valueOrNull;
    if (this.email.isSet) wire['email'] = this.email.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CustomerProfile',
      'patchKind': 'CustomerProfile',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CustomerProfilePatch diff(
    CustomerProfile previous,
    CustomerProfile next,
  ) {
    if (identical(previous, next)) return CustomerProfilePatch();
    final patch_tenantId = previous.tenantId != next.tenantId
        ? PatchValue<String>.set(next.tenantId)
        : const PatchValue<String>.unchanged();
    final patch_customerId = previous.customerId != next.customerId
        ? PatchValue<String>.set(next.customerId)
        : const PatchValue<String>.unchanged();
    final patch_displayName = previous.displayName != next.displayName
        ? PatchValue<String>.set(next.displayName)
        : const PatchValue<String>.unchanged();
    final patch_email = previous.email != next.email
        ? PatchValue<String>.set(next.email)
        : const PatchValue<String>.unchanged();
    return CustomerProfilePatch(
      tenantId: patch_tenantId,
      customerId: patch_customerId,
      displayName: patch_displayName,
      email: patch_email,
    );
  }

  static ZorphyBoundaryResult<CustomerProfilePatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? tenantIdValue;
    if (ops != null && ops.containsKey('tenantId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['tenantId'],
        '$prefix/tenantId',
        violations,
      );
      tenantIdValue = (() {
        final tenantIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/tenantId',
          violations,
        );
        return tenantIdDecoded == null
            ? null
            : PatchValue<String>.set(tenantIdDecoded);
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
    PatchValue<String>? displayNameValue;
    if (ops != null && ops.containsKey('displayName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['displayName'],
        '$prefix/displayName',
        violations,
      );
      displayNameValue = (() {
        final displayNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/displayName',
          violations,
        );
        return displayNameDecoded == null
            ? null
            : PatchValue<String>.set(displayNameDecoded);
      })();
    }
    PatchValue<String>? emailValue;
    if (ops != null && ops.containsKey('email')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['email'],
        '$prefix/email',
        violations,
      );
      emailValue = (() {
        final emailDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/email',
          violations,
        );
        return emailDecoded == null
            ? null
            : PatchValue<String>.set(emailDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerProfilePatch>(
        targetType: 'CustomerProfilePatch',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerProfilePatch>(
      CustomerProfilePatch(
        tenantId: tenantIdValue ?? const PatchValue<String>.unchanged(),
        customerId: customerIdValue ?? const PatchValue<String>.unchanged(),
        displayName: displayNameValue ?? const PatchValue<String>.unchanged(),
        email: emailValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class CustomerProfileMockData {
  CustomerProfileMockData._();

  static CustomerProfile single({
    int seed = 0,
    int depth = 0,
    CustomerProfileKey? key,
  }) {
    return CustomerProfile.fromTrusted(
      tenantId: key != null ? key.tenantId : 'tenantid-${seed}',
      customerId: key != null ? key.customerId : 'customerid-${seed}',
      displayName: 'displayname-${seed}',
      email: 'email-${seed}',
    );
  }

  static CustomerProfile? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomerProfile> list({int count = 10}) {
    return List<CustomerProfile>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static CustomerProfilePatch samplePatch() {
    var patch = CustomerProfilePatch();
    patch = patch.withTenantId('tenantid-${0}');
    patch = patch.withCustomerId('customerid-${0}');
    patch = patch.withDisplayName('displayname-${0}');
    patch = patch.withEmail('email-${0}');
    return patch;
  }
}

class CustomerProfileWireFixtures {
  CustomerProfileWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomerProfileMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('tenantId'));
    maps.add(Map<String, Object?>.of(base)..['tenantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('customerId'));
    maps.add(Map<String, Object?>.of(base)..['customerId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('displayName'));
    maps.add(Map<String, Object?>.of(base)..['displayName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('email'));
    maps.add(Map<String, Object?>.of(base)..['email'] = 12345);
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

/// Typed lenses over [CustomerProfile] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomerProfile.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomerProfileLenses {
  const CustomerProfileLenses();

  ZorphyLens<CustomerProfile, String> get tenantId =>
      const ZorphyLens<CustomerProfile, String>(
        path: CustomerProfile.tenantIdPointer,
        get: _getTenantId,
        set: _setTenantId,
      );

  static String _getTenantId(CustomerProfile root) => root.tenantId;

  static CustomerProfile _setTenantId(CustomerProfile root, String value) =>
      root.copyWith(tenantId: value);

  ZorphyLens<CustomerProfile, String> get customerId =>
      const ZorphyLens<CustomerProfile, String>(
        path: CustomerProfile.customerIdPointer,
        get: _getCustomerId,
        set: _setCustomerId,
      );

  static String _getCustomerId(CustomerProfile root) => root.customerId;

  static CustomerProfile _setCustomerId(CustomerProfile root, String value) =>
      root.copyWith(customerId: value);

  ZorphyLens<CustomerProfile, String> get displayName =>
      const ZorphyLens<CustomerProfile, String>(
        path: CustomerProfile.displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static String _getDisplayName(CustomerProfile root) => root.displayName;

  static CustomerProfile _setDisplayName(CustomerProfile root, String value) =>
      root.copyWith(displayName: value);

  ZorphyLens<CustomerProfile, String> get email =>
      const ZorphyLens<CustomerProfile, String>(
        path: CustomerProfile.emailPointer,
        get: _getEmail,
        set: _setEmail,
      );

  static String _getEmail(CustomerProfile root) => root.email;

  static CustomerProfile _setEmail(CustomerProfile root, String value) =>
      root.copyWith(email: value);
}

/// Typed field descriptors over [CustomerProfile] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomerProfileFields.all`.
abstract final class CustomerProfileFields {
  static const ZorphyField<CustomerProfile, String> tenantId =
      ZorphyField<CustomerProfile, String>(
        name: 'tenantId',
        jsonKey: 'tenantId',
        pointer: CustomerProfile.tenantIdPointer,
        get: _getTenantId,
        set: _setTenantId,
      );

  static const ZorphyField<CustomerProfile, String> customerId =
      ZorphyField<CustomerProfile, String>(
        name: 'customerId',
        jsonKey: 'customerId',
        pointer: CustomerProfile.customerIdPointer,
        get: _getCustomerId,
        set: _setCustomerId,
      );

  static const ZorphyField<CustomerProfile, String> displayName =
      ZorphyField<CustomerProfile, String>(
        name: 'displayName',
        jsonKey: 'displayName',
        pointer: CustomerProfile.displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static const ZorphyField<CustomerProfile, String> email =
      ZorphyField<CustomerProfile, String>(
        name: 'email',
        jsonKey: 'email',
        pointer: CustomerProfile.emailPointer,
        get: _getEmail,
        set: _setEmail,
      );

  static final List<ZorphyField<CustomerProfile, Object?>> all =
      List.unmodifiable([
        tenantId.asObject,
        customerId.asObject,
        displayName.asObject,
        email.asObject,
      ]);

  static const CustomerProfileKeyField key = CustomerProfileKeyField();

  static String _getTenantId(CustomerProfile root) => root.tenantId;

  static CustomerProfile _setTenantId(CustomerProfile root, String value) =>
      root.copyWith(tenantId: value);

  static String _getCustomerId(CustomerProfile root) => root.customerId;

  static CustomerProfile _setCustomerId(CustomerProfile root, String value) =>
      root.copyWith(customerId: value);

  static String _getDisplayName(CustomerProfile root) => root.displayName;

  static CustomerProfile _setDisplayName(CustomerProfile root, String value) =>
      root.copyWith(displayName: value);

  static String _getEmail(CustomerProfile root) => root.email;

  static CustomerProfile _setEmail(CustomerProfile root, String value) =>
      root.copyWith(email: value);
}

/// The composite principal-key field of [CustomerProfile]
/// (zorphy#997).
final class CustomerProfileKeyField {
  const CustomerProfileKeyField();

  ZorphyFilter<CustomerProfile> equals({
    required String tenantId,
    required String customerId,
  }) {
    return ZorphyAnd<CustomerProfile>(<ZorphyFilter<CustomerProfile>>[
      CustomerProfileFields.tenantId.equals(tenantId),
      CustomerProfileFields.customerId.equals(customerId),
    ]);
  }

  ZorphyFilter<CustomerProfile> isIn(Iterable<CustomerProfileKey> keys) {
    return ZorphyOr<CustomerProfile>([
      for (final key in keys)
        equals(tenantId: key.tenantId, customerId: key.customerId),
    ]);
  }

  ZorphyKeySort<CustomerProfile> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<CustomerProfile>(
      components: [
        CustomerProfileFields.tenantId.asObject,
        CustomerProfileFields.customerId.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<CustomerProfile> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<CustomerProfile>(
      components: [
        CustomerProfileFields.tenantId.asObject,
        CustomerProfileFields.customerId.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [CustomerProfile] (issue #251).
final class _CustomerProfileDescriptor
    implements
        ZorphyCompositeKeyDescriptor<CustomerProfile, CustomerProfileKey>,
        ZorphyPatchWireDecodable<CustomerProfile>,
        ZorphyKeyMapDigestible<CustomerProfile>,
        ZorphyCompositeKeyDigestible<CustomerProfile, CustomerProfileKey> {
  const _CustomerProfileDescriptor._();

  String get typeName {
    return 'CustomerProfile';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<CustomerProfile, Object?>> get principalKeyFields {
    return [
      Field<CustomerProfile, Object?>(
        'tenantId',
        (entity) => entity.tenantId,
        (entity, value) => entity.copyWith(tenantId: value as String),
      ),
      Field<CustomerProfile, Object?>(
        'customerId',
        (entity) => entity.customerId,
        (entity, value) => entity.copyWith(customerId: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(CustomerProfile entity) {
    return <String, Object?>{
      'tenantId': entity.tenantId,
      'customerId': entity.customerId,
    };
  }

  ZorphyBoundaryResult<void> validateKey(CustomerProfile entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CustomerProfile',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CustomerProfile entity) {
    return _keySegment('tenantId', entity.tenantId) +
        _keySegment('customerId', entity.customerId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(CustomerProfileKey key) {
    return _keySegment('tenantId', key.tenantId) +
        _keySegment('customerId', key.customerId);
  }

  Object? keyComponent(CustomerProfile entity, String field) {
    switch (field) {
      case 'tenantId':
        return entity.tenantId;
      case 'customerId':
        return entity.customerId;
    }
    return null;
  }

  ZorphyBoundaryResult<CustomerProfileKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['tenantId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: CustomerProfile.tenantIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['customerId'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: CustomerProfile.customerIdPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CustomerProfile',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((tenantId: c0 as String, customerId: c1 as String));
  }

  List<Field<CustomerProfile, Object?>> get fields {
    return [
      Field<CustomerProfile, Object?>(
        'tenantId',
        (entity) => entity.tenantId,
        (entity, value) => entity.copyWith(tenantId: value as String),
      ),
      Field<CustomerProfile, Object?>(
        'customerId',
        (entity) => entity.customerId,
        (entity, value) => entity.copyWith(customerId: value as String),
      ),
      Field<CustomerProfile, Object?>(
        'displayName',
        (entity) => entity.displayName,
        (entity, value) => entity.copyWith(displayName: value as String),
      ),
      Field<CustomerProfile, Object?>(
        'email',
        (entity) => entity.email,
        (entity, value) => entity.copyWith(email: value as String),
      ),
    ];
  }

  List<ZorphyIndex<CustomerProfile>> get indexes {
    return const <ZorphyIndex<CustomerProfile>>[];
  }

  ZorphyPatch<CustomerProfile> diff(
    CustomerProfile previous,
    CustomerProfile next,
  ) {
    return CustomerProfilePatch.diff(previous, next);
  }

  CustomerProfile applyPatch(
    CustomerProfile entity,
    ZorphyPatch<CustomerProfile> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CustomerProfile entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomerProfile> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomerProfile.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CustomerProfile>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CustomerProfilePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CustomerProfile>>>(
          (value) => BoundaryOk<ZorphyPatch<CustomerProfile>>(value),
          (error) => BoundaryErr<ZorphyPatch<CustomerProfile>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('tenantId', value.tenantId) +
            _keySegment('customerId', value.customerId),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<CustomerProfile, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CustomerProfile> a,
    ZorphyPatch<CustomerProfile> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<CustomerProfile> composePatches(
    ZorphyPatch<CustomerProfile> base,
    ZorphyPatch<CustomerProfile> next,
  ) {
    return base.compose(next);
  }
}
