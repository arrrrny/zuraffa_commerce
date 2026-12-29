// dart format width=80
part of 'profile_tenant.dart';

// ignore_for_file: type=lint
final class ProfileTenant
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const ProfileTenant.fromTrusted({
    required this.tenantId,
    required this.displayName,
    required this.storeNamespace,
    required this.role,
  });

  final String tenantId;

  final String displayName;

  final String storeNamespace;

  final String role;

  static const ProfileTenantLenses lenses = ProfileTenantLenses();

  static const ZorphySingleKeyDescriptor<ProfileTenant> descriptor =
      _ProfileTenantDescriptor._();

  static const String tenantIdPointer = '/tenantId';

  static const String displayNamePointer = '/displayName';

  static const String storeNamespacePointer = '/storeNamespace';

  static const String rolePointer = '/role';

  ProfileTenantCopyWith get copyWith => _ProfileTenantCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProfileTenant &&
        this.tenantId == other.tenantId &&
        this.displayName == other.displayName &&
        this.storeNamespace == other.storeNamespace &&
        this.role == other.role;
  }

  @override
  int get hashCode =>
      Object.hashAll([tenantId, displayName, storeNamespace, role]);

  @override
  String toString() =>
      'ProfileTenant(tenantId: ${tenantId}, displayName: ${displayName}, storeNamespace: ${storeNamespace}, role: ${role})';

  String get principalKey => tenantId;

  static ZorphyBoundaryResult<ProfileTenant> fromWire(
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
      return BoundaryErr<ProfileTenant>(
        targetType: 'ProfileTenant',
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
          'displayName',
          'storeNamespace',
          'role',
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
    final Object? raw_displayName = rawMap['displayName'];
    final String? _displayName = _boundaryAs<String>(
      raw_displayName,
      displayNamePointer,
      violations,
    );
    final Object? raw_storeNamespace = rawMap['storeNamespace'];
    final String? _storeNamespace = _boundaryAs<String>(
      raw_storeNamespace,
      storeNamespacePointer,
      violations,
    );
    final Object? raw_role = rawMap['role'];
    final String? _role = _boundaryAs<String>(
      raw_role,
      rolePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProfileTenant>(
        targetType: 'ProfileTenant',
        violations: violations,
      );
    }
    return BoundaryOk<ProfileTenant>(
      ProfileTenant.fromTrusted(
        tenantId: _tenantId!,
        displayName: _displayName!,
        storeNamespace: _storeNamespace!,
        role: _role!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProfileTenant',
      );
    }
    final map = <String, Object?>{};
    map['tenantId'] = this.tenantId;
    map['displayName'] = this.displayName;
    map['storeNamespace'] = this.storeNamespace;
    map['role'] = this.role;
    return map;
  }

  static ZorphyBoundaryResult<ProfileTenant> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProfileTenant.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProfileTenant].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProfileTenant, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      tenantIdPointer => ZorphyLens<ProfileTenant, Object?>(
        path: tenantIdPointer,
        get: (root) => root.tenantId,
        set: (root, value) => root.copyWith(tenantId: value as String),
      ),
      displayNamePointer => ZorphyLens<ProfileTenant, Object?>(
        path: displayNamePointer,
        get: (root) => root.displayName,
        set: (root, value) => root.copyWith(displayName: value as String),
      ),
      storeNamespacePointer => ZorphyLens<ProfileTenant, Object?>(
        path: storeNamespacePointer,
        get: (root) => root.storeNamespace,
        set: (root, value) => root.copyWith(storeNamespace: value as String),
      ),
      rolePointer => ZorphyLens<ProfileTenant, Object?>(
        path: rolePointer,
        get: (root) => root.role,
        set: (root, value) => root.copyWith(role: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ProfileTenantCopyWith {
  ProfileTenant call({
    String? tenantId,
    String? displayName,
    String? storeNamespace,
    String? role,
  });
}

final class _ProfileTenantCopyWith implements ProfileTenantCopyWith {
  const _ProfileTenantCopyWith(this._value);

  final ProfileTenant _value;

  @override
  ProfileTenant call({
    Object? tenantId,
    Object? displayName,
    Object? storeNamespace,
    Object? role,
  }) {
    _value;
    return ProfileTenant.fromTrusted(
      tenantId: tenantId == null ? _value.tenantId : tenantId as String,
      displayName: displayName == null
          ? _value.displayName
          : displayName as String,
      storeNamespace: storeNamespace == null
          ? _value.storeNamespace
          : storeNamespace as String,
      role: role == null ? _value.role : role as String,
    );
  }
}

final class ProfileTenantPatch implements ZorphyPatch<ProfileTenant> {
  ProfileTenantPatch({
    PatchValue<String> tenantId = const PatchValue.unchanged(),
    PatchValue<String> displayName = const PatchValue.unchanged(),
    PatchValue<String> storeNamespace = const PatchValue.unchanged(),
    PatchValue<String> role = const PatchValue.unchanged(),
  }) : tenantId = tenantId,
       displayName = displayName,
       storeNamespace = storeNamespace,
       role = role;

  final PatchValue<String> tenantId;

  final PatchValue<String> displayName;

  final PatchValue<String> storeNamespace;

  final PatchValue<String> role;

  ProfileTenantPatch withTenantId(String value) {
    return ProfileTenantPatch(
      tenantId: PatchValue.set(value),
      displayName: this.displayName,
      storeNamespace: this.storeNamespace,
      role: this.role,
    );
  }

  ProfileTenantPatch withDisplayName(String value) {
    return ProfileTenantPatch(
      tenantId: this.tenantId,
      displayName: PatchValue.set(value),
      storeNamespace: this.storeNamespace,
      role: this.role,
    );
  }

  ProfileTenantPatch withStoreNamespace(String value) {
    return ProfileTenantPatch(
      tenantId: this.tenantId,
      displayName: this.displayName,
      storeNamespace: PatchValue.set(value),
      role: this.role,
    );
  }

  ProfileTenantPatch withRole(String value) {
    return ProfileTenantPatch(
      tenantId: this.tenantId,
      displayName: this.displayName,
      storeNamespace: this.storeNamespace,
      role: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return tenantId.isUnchanged &&
        displayName.isUnchanged &&
        storeNamespace.isUnchanged &&
        role.isUnchanged;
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
            ? ProfileTenant.tenantIdPointer
            : '${ProfileTenant.tenantIdPointer}$pointer',
      );
    }
    for (final pointer in this.displayName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProfileTenant.displayNamePointer
            : '${ProfileTenant.displayNamePointer}$pointer',
      );
    }
    for (final pointer in this.storeNamespace.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProfileTenant.storeNamespacePointer
            : '${ProfileTenant.storeNamespacePointer}$pointer',
      );
    }
    for (final pointer in this.role.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProfileTenant.rolePointer
            : '${ProfileTenant.rolePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProfileTenant apply(covariant ProfileTenant target) {
    if (isEmpty) return target;
    return target.copyWith(
      tenantId: this.tenantId.isUnchanged
          ? target.tenantId
          : this.tenantId.valueOrNull,
      displayName: this.displayName.isUnchanged
          ? target.displayName
          : this.displayName.valueOrNull,
      storeNamespace: this.storeNamespace.isUnchanged
          ? target.storeNamespace
          : this.storeNamespace.valueOrNull,
      role: this.role.isUnchanged ? target.role : this.role.valueOrNull,
    );
  }

  @override
  ProfileTenantPatch compose(ZorphyPatch<ProfileTenant> next) {
    if (next.isEmpty) return this;
    if (next is! ProfileTenantPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProfileTenantPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProfileTenantPatch(
      tenantId: next.tenantId.isUnchanged ? this.tenantId : next.tenantId,
      displayName: next.displayName.isUnchanged
          ? this.displayName
          : next.displayName,
      storeNamespace: next.storeNamespace.isUnchanged
          ? this.storeNamespace
          : next.storeNamespace,
      role: next.role.isUnchanged ? this.role : next.role,
    );
  }

  @override
  ProfileTenantPatch invert(ProfileTenant before) {
    return ProfileTenantPatch(
      tenantId: this.tenantId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.tenantId),
      displayName: this.displayName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.displayName),
      storeNamespace: this.storeNamespace.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.storeNamespace),
      role: this.role.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.role),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.tenantId.isSet) wire['tenantId'] = this.tenantId.valueOrNull;
    if (this.displayName.isSet)
      wire['displayName'] = this.displayName.valueOrNull;
    if (this.storeNamespace.isSet)
      wire['storeNamespace'] = this.storeNamespace.valueOrNull;
    if (this.role.isSet) wire['role'] = this.role.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProfileTenant',
      'patchKind': 'ProfileTenant',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProfileTenantPatch diff(ProfileTenant previous, ProfileTenant next) {
    if (identical(previous, next)) return ProfileTenantPatch();
    final patch_tenantId = previous.tenantId != next.tenantId
        ? PatchValue<String>.set(next.tenantId)
        : const PatchValue<String>.unchanged();
    final patch_displayName = previous.displayName != next.displayName
        ? PatchValue<String>.set(next.displayName)
        : const PatchValue<String>.unchanged();
    final patch_storeNamespace = previous.storeNamespace != next.storeNamespace
        ? PatchValue<String>.set(next.storeNamespace)
        : const PatchValue<String>.unchanged();
    final patch_role = previous.role != next.role
        ? PatchValue<String>.set(next.role)
        : const PatchValue<String>.unchanged();
    return ProfileTenantPatch(
      tenantId: patch_tenantId,
      displayName: patch_displayName,
      storeNamespace: patch_storeNamespace,
      role: patch_role,
    );
  }

  static ZorphyBoundaryResult<ProfileTenantPatch> fromWire(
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
    PatchValue<String>? storeNamespaceValue;
    if (ops != null && ops.containsKey('storeNamespace')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['storeNamespace'],
        '$prefix/storeNamespace',
        violations,
      );
      storeNamespaceValue = (() {
        final storeNamespaceDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/storeNamespace',
          violations,
        );
        return storeNamespaceDecoded == null
            ? null
            : PatchValue<String>.set(storeNamespaceDecoded);
      })();
    }
    PatchValue<String>? roleValue;
    if (ops != null && ops.containsKey('role')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['role'],
        '$prefix/role',
        violations,
      );
      roleValue = (() {
        final roleDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/role',
          violations,
        );
        return roleDecoded == null ? null : PatchValue<String>.set(roleDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProfileTenantPatch>(
        targetType: 'ProfileTenantPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProfileTenantPatch>(
      ProfileTenantPatch(
        tenantId: tenantIdValue ?? const PatchValue<String>.unchanged(),
        displayName: displayNameValue ?? const PatchValue<String>.unchanged(),
        storeNamespace:
            storeNamespaceValue ?? const PatchValue<String>.unchanged(),
        role: roleValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class ProfileTenantMockData {
  ProfileTenantMockData._();

  static ProfileTenant single({int seed = 0, int depth = 0}) {
    return ProfileTenant.fromTrusted(
      tenantId: 'tenantid-${seed}',
      displayName: 'displayname-${seed}',
      storeNamespace: 'storenamespace-${seed}',
      role: 'role-${seed}',
    );
  }

  static ProfileTenant? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProfileTenant> list({int count = 10}) {
    return List<ProfileTenant>.generate(count, (index) => single(seed: index));
  }

  static ProfileTenantPatch samplePatch() {
    var patch = ProfileTenantPatch();
    patch = patch.withTenantId('tenantid-${0}');
    patch = patch.withDisplayName('displayname-${0}');
    patch = patch.withStoreNamespace('storenamespace-${0}');
    patch = patch.withRole('role-${0}');
    return patch;
  }
}

class ProfileTenantWireFixtures {
  ProfileTenantWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProfileTenantMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('tenantId'));
    maps.add(Map<String, Object?>.of(base)..['tenantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('displayName'));
    maps.add(Map<String, Object?>.of(base)..['displayName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('storeNamespace'));
    maps.add(Map<String, Object?>.of(base)..['storeNamespace'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('role'));
    maps.add(Map<String, Object?>.of(base)..['role'] = 12345);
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

/// Typed lenses over [ProfileTenant] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProfileTenant.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProfileTenantLenses {
  const ProfileTenantLenses();

  ZorphyLens<ProfileTenant, String> get tenantId =>
      const ZorphyLens<ProfileTenant, String>(
        path: ProfileTenant.tenantIdPointer,
        get: _getTenantId,
        set: _setTenantId,
      );

  static String _getTenantId(ProfileTenant root) => root.tenantId;

  static ProfileTenant _setTenantId(ProfileTenant root, String value) =>
      root.copyWith(tenantId: value);

  ZorphyLens<ProfileTenant, String> get displayName =>
      const ZorphyLens<ProfileTenant, String>(
        path: ProfileTenant.displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static String _getDisplayName(ProfileTenant root) => root.displayName;

  static ProfileTenant _setDisplayName(ProfileTenant root, String value) =>
      root.copyWith(displayName: value);

  ZorphyLens<ProfileTenant, String> get storeNamespace =>
      const ZorphyLens<ProfileTenant, String>(
        path: ProfileTenant.storeNamespacePointer,
        get: _getStoreNamespace,
        set: _setStoreNamespace,
      );

  static String _getStoreNamespace(ProfileTenant root) => root.storeNamespace;

  static ProfileTenant _setStoreNamespace(ProfileTenant root, String value) =>
      root.copyWith(storeNamespace: value);

  ZorphyLens<ProfileTenant, String> get role =>
      const ZorphyLens<ProfileTenant, String>(
        path: ProfileTenant.rolePointer,
        get: _getRole,
        set: _setRole,
      );

  static String _getRole(ProfileTenant root) => root.role;

  static ProfileTenant _setRole(ProfileTenant root, String value) =>
      root.copyWith(role: value);
}

/// Typed field descriptors over [ProfileTenant] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProfileTenantFields.all`.
abstract final class ProfileTenantFields {
  static const ZorphyField<ProfileTenant, String> tenantId =
      ZorphyField<ProfileTenant, String>(
        name: 'tenantId',
        jsonKey: 'tenantId',
        pointer: ProfileTenant.tenantIdPointer,
        get: _getTenantId,
        set: _setTenantId,
      );

  static const ZorphyField<ProfileTenant, String> displayName =
      ZorphyField<ProfileTenant, String>(
        name: 'displayName',
        jsonKey: 'displayName',
        pointer: ProfileTenant.displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static const ZorphyField<ProfileTenant, String> storeNamespace =
      ZorphyField<ProfileTenant, String>(
        name: 'storeNamespace',
        jsonKey: 'storeNamespace',
        pointer: ProfileTenant.storeNamespacePointer,
        get: _getStoreNamespace,
        set: _setStoreNamespace,
      );

  static const ZorphyField<ProfileTenant, String> role =
      ZorphyField<ProfileTenant, String>(
        name: 'role',
        jsonKey: 'role',
        pointer: ProfileTenant.rolePointer,
        get: _getRole,
        set: _setRole,
      );

  static final List<ZorphyField<ProfileTenant, Object?>> all =
      List.unmodifiable([
        tenantId.asObject,
        displayName.asObject,
        storeNamespace.asObject,
        role.asObject,
      ]);

  static String _getTenantId(ProfileTenant root) => root.tenantId;

  static ProfileTenant _setTenantId(ProfileTenant root, String value) =>
      root.copyWith(tenantId: value);

  static String _getDisplayName(ProfileTenant root) => root.displayName;

  static ProfileTenant _setDisplayName(ProfileTenant root, String value) =>
      root.copyWith(displayName: value);

  static String _getStoreNamespace(ProfileTenant root) => root.storeNamespace;

  static ProfileTenant _setStoreNamespace(ProfileTenant root, String value) =>
      root.copyWith(storeNamespace: value);

  static String _getRole(ProfileTenant root) => root.role;

  static ProfileTenant _setRole(ProfileTenant root, String value) =>
      root.copyWith(role: value);
}

/// The reflection-free descriptor for [ProfileTenant] (issue #251).
final class _ProfileTenantDescriptor
    implements
        ZorphySingleKeyDescriptor<ProfileTenant>,
        ZorphyPatchWireDecodable<ProfileTenant>,
        ZorphyKeyMapDigestible<ProfileTenant>,
        ZorphySingleKeyDigestible<ProfileTenant> {
  const _ProfileTenantDescriptor._();

  String get typeName {
    return 'ProfileTenant';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ProfileTenant, Object?>> get principalKeyFields {
    return [
      Field<ProfileTenant, Object?>(
        'tenantId',
        (entity) => entity.tenantId,
        (entity, value) => entity.copyWith(tenantId: value as String),
      ),
    ];
  }

  Field<ProfileTenant, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ProfileTenant entity) {
    return <String, Object?>{'tenantId': entity.tenantId};
  }

  ZorphyBoundaryResult<void> validateKey(ProfileTenant entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProfileTenant',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProfileTenant entity) {
    return _keySegment('tenantId', entity.tenantId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'tenantId', 'expected String');
    }
    return _keySegment('tenantId', key);
  }

  Object? keyComponent(ProfileTenant entity, String field) {
    switch (field) {
      case 'tenantId':
        return entity.tenantId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['tenantId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ProfileTenant.tenantIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProfileTenant',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<ProfileTenant, Object?>> get fields {
    return [
      Field<ProfileTenant, Object?>(
        'tenantId',
        (entity) => entity.tenantId,
        (entity, value) => entity.copyWith(tenantId: value as String),
      ),
      Field<ProfileTenant, Object?>(
        'displayName',
        (entity) => entity.displayName,
        (entity, value) => entity.copyWith(displayName: value as String),
      ),
      Field<ProfileTenant, Object?>(
        'storeNamespace',
        (entity) => entity.storeNamespace,
        (entity, value) => entity.copyWith(storeNamespace: value as String),
      ),
      Field<ProfileTenant, Object?>(
        'role',
        (entity) => entity.role,
        (entity, value) => entity.copyWith(role: value as String),
      ),
    ];
  }

  List<ZorphyIndex<ProfileTenant>> get indexes {
    return const <ZorphyIndex<ProfileTenant>>[];
  }

  ZorphyPatch<ProfileTenant> diff(ProfileTenant previous, ProfileTenant next) {
    return ProfileTenantPatch.diff(previous, next);
  }

  ProfileTenant applyPatch(
    ProfileTenant entity,
    ZorphyPatch<ProfileTenant> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProfileTenant entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProfileTenant> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProfileTenant.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProfileTenant>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProfileTenantPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProfileTenant>>>(
          (value) => BoundaryOk<ZorphyPatch<ProfileTenant>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProfileTenant>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('tenantId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(ProfileTenant entity) {
    return entity.tenantId;
  }

  Field<ProfileTenant, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProfileTenant> a,
    ZorphyPatch<ProfileTenant> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ProfileTenant> composePatches(
    ZorphyPatch<ProfileTenant> base,
    ZorphyPatch<ProfileTenant> next,
  ) {
    return base.compose(next);
  }
}
