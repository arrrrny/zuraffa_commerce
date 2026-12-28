// dart format width=80
part of 'collection.dart';

// ignore_for_file: type=lint
final class Collection
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Collection.fromTrusted({
    required this.collectionId,
    required this.title,
    required this.slug,
    required List<String> productKeys,
  }) : productKeys = List<String>.unmodifiable(productKeys);

  final String collectionId;

  final String title;

  final String slug;

  final List<String> productKeys;

  static const CollectionLenses lenses = CollectionLenses();

  static const ZorphySingleKeyDescriptor<Collection> descriptor =
      _CollectionDescriptor._();

  static const String collectionIdPointer = '/collectionId';

  static const String titlePointer = '/title';

  static const String slugPointer = '/slug';

  static const String productKeysPointer = '/productKeys';

  CollectionCopyWith get copyWith => _CollectionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Collection &&
        this.collectionId == other.collectionId &&
        this.title == other.title &&
        this.slug == other.slug &&
        ZorphyCollections.equals(this.productKeys, other.productKeys);
  }

  @override
  int get hashCode => Object.hashAll([
    collectionId,
    title,
    slug,
    ZorphyCollections.hash(productKeys),
  ]);

  @override
  String toString() =>
      'Collection(collectionId: ${collectionId}, title: ${title}, slug: ${slug}, productKeys: ${productKeys})';

  String get principalKey => collectionId;

  static ZorphyBoundaryResult<Collection> fromWire(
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
      return BoundaryErr<Collection>(
        targetType: 'Collection',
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
          'collectionId',
          'title',
          'slug',
          'productKeys',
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
    final Object? raw_collectionId = rawMap['collectionId'];
    final String? _collectionId = _boundaryAs<String>(
      raw_collectionId,
      collectionIdPointer,
      violations,
    );
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_productKeys = rawMap['productKeys'];
    List<String>? _productKeys;
    final list_productKeys = _boundaryList(
      raw_productKeys,
      productKeysPointer,
      violations,
    );
    if (list_productKeys != null) {
      final decoded_productKeys = <String>[];
      for (var i = 0; i < list_productKeys.length; i++) {
        final path_productKeys = productKeysPointer + '[$i]';
        final element_productKeys = _boundaryAs<String>(
          list_productKeys[i],
          path_productKeys,
          violations,
        );
        if (element_productKeys != null) {
          decoded_productKeys.add(element_productKeys);
        }
      }
      _productKeys = decoded_productKeys;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Collection>(
        targetType: 'Collection',
        violations: violations,
      );
    }
    return BoundaryOk<Collection>(
      Collection.fromTrusted(
        collectionId: _collectionId!,
        title: _title!,
        slug: _slug!,
        productKeys: _productKeys!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Collection',
      );
    }
    final map = <String, Object?>{};
    map['collectionId'] = this.collectionId;
    map['title'] = this.title;
    map['slug'] = this.slug;
    map['productKeys'] = this.productKeys;
    return map;
  }

  static ZorphyBoundaryResult<Collection> fromJson(Map<String, dynamic> json) {
    return Collection.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Collection].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Collection, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      collectionIdPointer => ZorphyLens<Collection, Object?>(
        path: collectionIdPointer,
        get: (root) => root.collectionId,
        set: (root, value) => root.copyWith(collectionId: value as String),
      ),
      titlePointer => ZorphyLens<Collection, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      slugPointer => ZorphyLens<Collection, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      productKeysPointer => ZorphyLens<Collection, Object?>(
        path: productKeysPointer,
        get: (root) => root.productKeys,
        set: (root, value) => root.copyWith(productKeys: value as List<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionCopyWith {
  Collection call({
    String? collectionId,
    String? title,
    String? slug,
    List<String>? productKeys,
  });
}

final class _CollectionCopyWith implements CollectionCopyWith {
  const _CollectionCopyWith(this._value);

  final Collection _value;

  @override
  Collection call({
    Object? collectionId,
    Object? title,
    Object? slug,
    Object? productKeys,
  }) {
    _value;
    return Collection.fromTrusted(
      collectionId: collectionId == null
          ? _value.collectionId
          : collectionId as String,
      title: title == null ? _value.title : title as String,
      slug: slug == null ? _value.slug : slug as String,
      productKeys: productKeys == null
          ? _value.productKeys
          : productKeys as List<String>,
    );
  }
}

final class CollectionPatch implements ZorphyPatch<Collection> {
  CollectionPatch({
    PatchValue<String> collectionId = const PatchValue.unchanged(),
    PatchValue<String> title = const PatchValue.unchanged(),
    PatchValue<String> slug = const PatchValue.unchanged(),
    PatchValue<List<String>> productKeys = const PatchValue.unchanged(),
  }) : collectionId = collectionId,
       title = title,
       slug = slug,
       productKeys = productKeys;

  final PatchValue<String> collectionId;

  final PatchValue<String> title;

  final PatchValue<String> slug;

  final PatchValue<List<String>> productKeys;

  CollectionPatch withCollectionId(String value) {
    return CollectionPatch(
      collectionId: PatchValue.set(value),
      title: this.title,
      slug: this.slug,
      productKeys: this.productKeys,
    );
  }

  CollectionPatch withTitle(String value) {
    return CollectionPatch(
      collectionId: this.collectionId,
      title: PatchValue.set(value),
      slug: this.slug,
      productKeys: this.productKeys,
    );
  }

  CollectionPatch withSlug(String value) {
    return CollectionPatch(
      collectionId: this.collectionId,
      title: this.title,
      slug: PatchValue.set(value),
      productKeys: this.productKeys,
    );
  }

  CollectionPatch withProductKeys(List<String> value) {
    return CollectionPatch(
      collectionId: this.collectionId,
      title: this.title,
      slug: this.slug,
      productKeys: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return collectionId.isUnchanged &&
        title.isUnchanged &&
        slug.isUnchanged &&
        productKeys.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.collectionId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.collectionIdPointer
            : '${Collection.collectionIdPointer}$pointer',
      );
    }
    for (final pointer in this.title.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.titlePointer
            : '${Collection.titlePointer}$pointer',
      );
    }
    for (final pointer in this.slug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.slugPointer
            : '${Collection.slugPointer}$pointer',
      );
    }
    for (final pointer in this.productKeys.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.productKeysPointer
            : '${Collection.productKeysPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Collection apply(covariant Collection target) {
    if (isEmpty) return target;
    return target.copyWith(
      collectionId: this.collectionId.isUnchanged
          ? target.collectionId
          : this.collectionId.valueOrNull,
      title: this.title.isUnchanged ? target.title : this.title.valueOrNull,
      slug: this.slug.isUnchanged ? target.slug : this.slug.valueOrNull,
      productKeys: this.productKeys.isUnchanged
          ? target.productKeys
          : this.productKeys.valueOrNull,
    );
  }

  @override
  CollectionPatch compose(ZorphyPatch<Collection> next) {
    if (next.isEmpty) return this;
    if (next is! CollectionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CollectionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CollectionPatch(
      collectionId: next.collectionId.isUnchanged
          ? this.collectionId
          : next.collectionId,
      title: next.title.isUnchanged ? this.title : next.title,
      slug: next.slug.isUnchanged ? this.slug : next.slug,
      productKeys: next.productKeys.isUnchanged
          ? this.productKeys
          : next.productKeys,
    );
  }

  @override
  CollectionPatch invert(Collection before) {
    return CollectionPatch(
      collectionId: this.collectionId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.collectionId),
      title: this.title.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.title),
      slug: this.slug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slug),
      productKeys: this.productKeys.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.productKeys),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.collectionId.isSet)
      wire['collectionId'] = this.collectionId.valueOrNull;
    if (this.title.isSet) wire['title'] = this.title.valueOrNull;
    if (this.slug.isSet) wire['slug'] = this.slug.valueOrNull;
    if (this.productKeys.isSet)
      wire['productKeys'] = this.productKeys.valueOrNull
          ?.map((element) => element)
          .toList();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Collection',
      'patchKind': 'Collection',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CollectionPatch diff(Collection previous, Collection next) {
    if (identical(previous, next)) return CollectionPatch();
    final patch_collectionId = previous.collectionId != next.collectionId
        ? PatchValue<String>.set(next.collectionId)
        : const PatchValue<String>.unchanged();
    final patch_title = previous.title != next.title
        ? PatchValue<String>.set(next.title)
        : const PatchValue<String>.unchanged();
    final patch_slug = previous.slug != next.slug
        ? PatchValue<String>.set(next.slug)
        : const PatchValue<String>.unchanged();
    final patch_productKeys =
        !zorphyCollectionEquals(previous.productKeys, next.productKeys)
        ? PatchValue<List<String>>.set(next.productKeys)
        : const PatchValue<List<String>>.unchanged();
    return CollectionPatch(
      collectionId: patch_collectionId,
      title: patch_title,
      slug: patch_slug,
      productKeys: patch_productKeys,
    );
  }

  static ZorphyBoundaryResult<CollectionPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? collectionIdValue;
    if (ops != null && ops.containsKey('collectionId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['collectionId'],
        '$prefix/collectionId',
        violations,
      );
      collectionIdValue = (() {
        final collectionIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/collectionId',
          violations,
        );
        return collectionIdDecoded == null
            ? null
            : PatchValue<String>.set(collectionIdDecoded);
      })();
    }
    PatchValue<String>? titleValue;
    if (ops != null && ops.containsKey('title')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['title'],
        '$prefix/title',
        violations,
      );
      titleValue = (() {
        final titleDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/title',
          violations,
        );
        return titleDecoded == null
            ? null
            : PatchValue<String>.set(titleDecoded);
      })();
    }
    PatchValue<String>? slugValue;
    if (ops != null && ops.containsKey('slug')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['slug'],
        '$prefix/slug',
        violations,
      );
      slugValue = (() {
        final slugDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/slug',
          violations,
        );
        return slugDecoded == null ? null : PatchValue<String>.set(slugDecoded);
      })();
    }
    PatchValue<List<String>>? productKeysValue;
    if (ops != null && ops.containsKey('productKeys')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['productKeys'],
        '$prefix/productKeys',
        violations,
      );
      productKeysValue = (() {
        final productKeysDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/productKeys',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return productKeysDecoded == null
            ? null
            : PatchValue<List<String>>.set(productKeysDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CollectionPatch>(
        targetType: 'CollectionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionPatch>(
      CollectionPatch(
        collectionId: collectionIdValue ?? const PatchValue<String>.unchanged(),
        title: titleValue ?? const PatchValue<String>.unchanged(),
        slug: slugValue ?? const PatchValue<String>.unchanged(),
        productKeys:
            productKeysValue ?? const PatchValue<List<String>>.unchanged(),
      ),
    );
  }
}

class CollectionMockData {
  CollectionMockData._();

  static Collection single({int seed = 0, int depth = 0}) {
    return Collection.fromTrusted(
      collectionId: 'collectionid-${seed}',
      title: 'title-${seed}',
      slug: 'slug-${seed}',
      productKeys: ['productkeys-${seed}'],
    );
  }

  static Collection? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Collection> list({int count = 10}) {
    return List<Collection>.generate(count, (index) => single(seed: index));
  }

  static CollectionPatch samplePatch() {
    var patch = CollectionPatch();
    patch = patch.withCollectionId('collectionid-${0}');
    patch = patch.withTitle('title-${0}');
    patch = patch.withSlug('slug-${0}');
    patch = patch.withProductKeys(['productkeys-${0}']);
    return patch;
  }
}

class CollectionWireFixtures {
  CollectionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CollectionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('collectionId'));
    maps.add(Map<String, Object?>.of(base)..['collectionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('title'));
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productKeys'));
    maps.add(Map<String, Object?>.of(base)..['productKeys'] = 'not-a-list');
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

/// Typed lenses over [Collection] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Collection.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionLenses {
  const CollectionLenses();

  ZorphyLens<Collection, String> get collectionId =>
      const ZorphyLens<Collection, String>(
        path: Collection.collectionIdPointer,
        get: _getCollectionId,
        set: _setCollectionId,
      );

  static String _getCollectionId(Collection root) => root.collectionId;

  static Collection _setCollectionId(Collection root, String value) =>
      root.copyWith(collectionId: value);

  ZorphyLens<Collection, String> get title =>
      const ZorphyLens<Collection, String>(
        path: Collection.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(Collection root) => root.title;

  static Collection _setTitle(Collection root, String value) =>
      root.copyWith(title: value);

  ZorphyLens<Collection, String> get slug =>
      const ZorphyLens<Collection, String>(
        path: Collection.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(Collection root) => root.slug;

  static Collection _setSlug(Collection root, String value) =>
      root.copyWith(slug: value);

  ZorphyLens<Collection, List<String>> get productKeys =>
      const ZorphyLens<Collection, List<String>>(
        path: Collection.productKeysPointer,
        get: _getProductKeys,
        set: _setProductKeys,
      );

  static List<String> _getProductKeys(Collection root) => root.productKeys;

  static Collection _setProductKeys(Collection root, List<String> value) =>
      root.copyWith(productKeys: value);
}

/// Typed field descriptors over [Collection] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionFields.all`.
abstract final class CollectionFields {
  static const ZorphyField<Collection, String> collectionId =
      ZorphyField<Collection, String>(
        name: 'collectionId',
        jsonKey: 'collectionId',
        pointer: Collection.collectionIdPointer,
        get: _getCollectionId,
        set: _setCollectionId,
      );

  static const ZorphyField<Collection, String> title =
      ZorphyField<Collection, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: Collection.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<Collection, String> slug =
      ZorphyField<Collection, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: Collection.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<Collection, List<String>> productKeys =
      ZorphyField<Collection, List<String>>(
        name: 'productKeys',
        jsonKey: 'productKeys',
        pointer: Collection.productKeysPointer,
        get: _getProductKeys,
        set: _setProductKeys,
      );

  static final List<ZorphyField<Collection, Object?>> all = List.unmodifiable([
    collectionId.asObject,
    title.asObject,
    slug.asObject,
    productKeys.asObject,
  ]);

  static String _getCollectionId(Collection root) => root.collectionId;

  static Collection _setCollectionId(Collection root, String value) =>
      root.copyWith(collectionId: value);

  static String _getTitle(Collection root) => root.title;

  static Collection _setTitle(Collection root, String value) =>
      root.copyWith(title: value);

  static String _getSlug(Collection root) => root.slug;

  static Collection _setSlug(Collection root, String value) =>
      root.copyWith(slug: value);

  static List<String> _getProductKeys(Collection root) => root.productKeys;

  static Collection _setProductKeys(Collection root, List<String> value) =>
      root.copyWith(productKeys: value);
}

/// The reflection-free descriptor for [Collection] (issue #251).
final class _CollectionDescriptor
    implements
        ZorphySingleKeyDescriptor<Collection>,
        ZorphyPatchWireDecodable<Collection>,
        ZorphyKeyMapDigestible<Collection>,
        ZorphySingleKeyDigestible<Collection> {
  const _CollectionDescriptor._();

  String get typeName {
    return 'Collection';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<Collection, Object?>> get principalKeyFields {
    return [
      Field<Collection, Object?>(
        'collectionId',
        (entity) => entity.collectionId,
        (entity, value) => entity.copyWith(collectionId: value as String),
      ),
    ];
  }

  Field<Collection, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Collection entity) {
    return <String, Object?>{'collectionId': entity.collectionId};
  }

  ZorphyBoundaryResult<void> validateKey(Collection entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Collection',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Collection entity) {
    return _keySegment('collectionId', entity.collectionId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'collectionId', 'expected String');
    }
    return _keySegment('collectionId', key);
  }

  Object? keyComponent(Collection entity, String field) {
    switch (field) {
      case 'collectionId':
        return entity.collectionId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['collectionId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Collection.collectionIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Collection',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<Collection, Object?>> get fields {
    return [
      Field<Collection, Object?>(
        'collectionId',
        (entity) => entity.collectionId,
        (entity, value) => entity.copyWith(collectionId: value as String),
      ),
      Field<Collection, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String),
      ),
      Field<Collection, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      Field<Collection, Object?>(
        'productKeys',
        (entity) => entity.productKeys,
        (entity, value) => entity.copyWith(productKeys: value as List<String>),
      ),
    ];
  }

  List<ZorphyIndex<Collection>> get indexes {
    return const <ZorphyIndex<Collection>>[];
  }

  ZorphyPatch<Collection> diff(Collection previous, Collection next) {
    return CollectionPatch.diff(previous, next);
  }

  Collection applyPatch(Collection entity, ZorphyPatch<Collection> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Collection entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Collection> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Collection.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Collection>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CollectionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Collection>>>(
          (value) => BoundaryOk<ZorphyPatch<Collection>>(value),
          (error) => BoundaryErr<ZorphyPatch<Collection>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('collectionId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Collection entity) {
    return entity.collectionId;
  }

  Field<Collection, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Collection> a,
    ZorphyPatch<Collection> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<Collection> composePatches(
    ZorphyPatch<Collection> base,
    ZorphyPatch<Collection> next,
  ) {
    return base.compose(next);
  }
}
