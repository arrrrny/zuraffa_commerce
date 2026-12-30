// dart format width=80
part of 'storefront_page.dart';

// ignore_for_file: type=lint
final class StorefrontPage
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const StorefrontPage.fromTrusted({
    required this.slug,
    required this.title,
    required this.body,
    required this.publishedAt,
  });

  final String slug;

  final String title;

  final String body;

  final DateTime publishedAt;

  static const StorefrontPageLenses lenses = StorefrontPageLenses();

  static const ZorphySingleKeyDescriptor<StorefrontPage> descriptor =
      _StorefrontPageDescriptor._();

  static const String slugPointer = '/slug';

  static const String titlePointer = '/title';

  static const String bodyPointer = '/body';

  static const String publishedAtPointer = '/publishedAt';

  StorefrontPageCopyWith get copyWith => _StorefrontPageCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StorefrontPage &&
        this.slug == other.slug &&
        this.title == other.title &&
        this.body == other.body &&
        this.publishedAt == other.publishedAt;
  }

  @override
  int get hashCode => Object.hashAll([slug, title, body, publishedAt]);

  @override
  String toString() =>
      'StorefrontPage(slug: ${slug}, title: ${title}, body: ${body}, publishedAt: ${publishedAt})';

  String get principalKey => slug;

  static ZorphyBoundaryResult<StorefrontPage> fromWire(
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
      return BoundaryErr<StorefrontPage>(
        targetType: 'StorefrontPage',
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
        if (!<String>{'slug', 'title', 'body', 'publishedAt'}.contains(key)) {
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
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_body = rawMap['body'];
    final String? _body = _boundaryAs<String>(
      raw_body,
      bodyPointer,
      violations,
    );
    final Object? raw_publishedAt = rawMap['publishedAt'];
    final DateTime? _publishedAt = _boundaryDateTime(
      raw_publishedAt,
      publishedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<StorefrontPage>(
        targetType: 'StorefrontPage',
        violations: violations,
      );
    }
    return BoundaryOk<StorefrontPage>(
      StorefrontPage.fromTrusted(
        slug: _slug!,
        title: _title!,
        body: _body!,
        publishedAt: _publishedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StorefrontPage',
      );
    }
    final map = <String, Object?>{};
    map['slug'] = this.slug;
    map['title'] = this.title;
    map['body'] = this.body;
    map['publishedAt'] = this.publishedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<StorefrontPage> fromJson(
    Map<String, dynamic> json,
  ) {
    return StorefrontPage.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StorefrontPage].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StorefrontPage, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      slugPointer => ZorphyLens<StorefrontPage, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      titlePointer => ZorphyLens<StorefrontPage, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      bodyPointer => ZorphyLens<StorefrontPage, Object?>(
        path: bodyPointer,
        get: (root) => root.body,
        set: (root, value) => root.copyWith(body: value as String),
      ),
      publishedAtPointer => ZorphyLens<StorefrontPage, Object?>(
        path: publishedAtPointer,
        get: (root) => root.publishedAt,
        set: (root, value) => root.copyWith(publishedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class StorefrontPageCopyWith {
  StorefrontPage call({
    String? slug,
    String? title,
    String? body,
    DateTime? publishedAt,
  });
}

final class _StorefrontPageCopyWith implements StorefrontPageCopyWith {
  const _StorefrontPageCopyWith(this._value);

  final StorefrontPage _value;

  @override
  StorefrontPage call({
    Object? slug,
    Object? title,
    Object? body,
    Object? publishedAt,
  }) {
    _value;
    return StorefrontPage.fromTrusted(
      slug: slug == null ? _value.slug : slug as String,
      title: title == null ? _value.title : title as String,
      body: body == null ? _value.body : body as String,
      publishedAt: publishedAt == null
          ? _value.publishedAt
          : publishedAt as DateTime,
    );
  }
}

final class StorefrontPagePatch implements ZorphyPatch<StorefrontPage> {
  StorefrontPagePatch({
    PatchValue<String> slug = const PatchValue.unchanged(),
    PatchValue<String> title = const PatchValue.unchanged(),
    PatchValue<String> body = const PatchValue.unchanged(),
    PatchValue<DateTime> publishedAt = const PatchValue.unchanged(),
  }) : slug = slug,
       title = title,
       body = body,
       publishedAt = publishedAt;

  final PatchValue<String> slug;

  final PatchValue<String> title;

  final PatchValue<String> body;

  final PatchValue<DateTime> publishedAt;

  StorefrontPagePatch withSlug(String value) {
    return StorefrontPagePatch(
      slug: PatchValue.set(value),
      title: this.title,
      body: this.body,
      publishedAt: this.publishedAt,
    );
  }

  StorefrontPagePatch withTitle(String value) {
    return StorefrontPagePatch(
      slug: this.slug,
      title: PatchValue.set(value),
      body: this.body,
      publishedAt: this.publishedAt,
    );
  }

  StorefrontPagePatch withBody(String value) {
    return StorefrontPagePatch(
      slug: this.slug,
      title: this.title,
      body: PatchValue.set(value),
      publishedAt: this.publishedAt,
    );
  }

  StorefrontPagePatch withPublishedAt(DateTime value) {
    return StorefrontPagePatch(
      slug: this.slug,
      title: this.title,
      body: this.body,
      publishedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return slug.isUnchanged &&
        title.isUnchanged &&
        body.isUnchanged &&
        publishedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.slug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StorefrontPage.slugPointer
            : '${StorefrontPage.slugPointer}$pointer',
      );
    }
    for (final pointer in this.title.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StorefrontPage.titlePointer
            : '${StorefrontPage.titlePointer}$pointer',
      );
    }
    for (final pointer in this.body.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StorefrontPage.bodyPointer
            : '${StorefrontPage.bodyPointer}$pointer',
      );
    }
    for (final pointer in this.publishedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? StorefrontPage.publishedAtPointer
            : '${StorefrontPage.publishedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  StorefrontPage apply(covariant StorefrontPage target) {
    if (isEmpty) return target;
    return target.copyWith(
      slug: this.slug.isUnchanged ? target.slug : this.slug.valueOrNull,
      title: this.title.isUnchanged ? target.title : this.title.valueOrNull,
      body: this.body.isUnchanged ? target.body : this.body.valueOrNull,
      publishedAt: this.publishedAt.isUnchanged
          ? target.publishedAt
          : this.publishedAt.valueOrNull,
    );
  }

  @override
  StorefrontPagePatch compose(ZorphyPatch<StorefrontPage> next) {
    if (next.isEmpty) return this;
    if (next is! StorefrontPagePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'StorefrontPagePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return StorefrontPagePatch(
      slug: next.slug.isUnchanged ? this.slug : next.slug,
      title: next.title.isUnchanged ? this.title : next.title,
      body: next.body.isUnchanged ? this.body : next.body,
      publishedAt: next.publishedAt.isUnchanged
          ? this.publishedAt
          : next.publishedAt,
    );
  }

  @override
  StorefrontPagePatch invert(StorefrontPage before) {
    return StorefrontPagePatch(
      slug: this.slug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slug),
      title: this.title.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.title),
      body: this.body.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.body),
      publishedAt: this.publishedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.publishedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.slug.isSet) wire['slug'] = this.slug.valueOrNull;
    if (this.title.isSet) wire['title'] = this.title.valueOrNull;
    if (this.body.isSet) wire['body'] = this.body.valueOrNull;
    if (this.publishedAt.isSet)
      wire['publishedAt'] = this.publishedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'StorefrontPage',
      'patchKind': 'StorefrontPage',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static StorefrontPagePatch diff(
    StorefrontPage previous,
    StorefrontPage next,
  ) {
    if (identical(previous, next)) return StorefrontPagePatch();
    final patch_slug = previous.slug != next.slug
        ? PatchValue<String>.set(next.slug)
        : const PatchValue<String>.unchanged();
    final patch_title = previous.title != next.title
        ? PatchValue<String>.set(next.title)
        : const PatchValue<String>.unchanged();
    final patch_body = previous.body != next.body
        ? PatchValue<String>.set(next.body)
        : const PatchValue<String>.unchanged();
    final patch_publishedAt = previous.publishedAt != next.publishedAt
        ? PatchValue<DateTime>.set(next.publishedAt)
        : const PatchValue<DateTime>.unchanged();
    return StorefrontPagePatch(
      slug: patch_slug,
      title: patch_title,
      body: patch_body,
      publishedAt: patch_publishedAt,
    );
  }

  static ZorphyBoundaryResult<StorefrontPagePatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<String>? bodyValue;
    if (ops != null && ops.containsKey('body')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['body'],
        '$prefix/body',
        violations,
      );
      bodyValue = (() {
        final bodyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/body',
          violations,
        );
        return bodyDecoded == null ? null : PatchValue<String>.set(bodyDecoded);
      })();
    }
    PatchValue<DateTime>? publishedAtValue;
    if (ops != null && ops.containsKey('publishedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['publishedAt'],
        '$prefix/publishedAt',
        violations,
      );
      publishedAtValue = (() {
        final publishedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/publishedAt',
          violations,
        );
        return publishedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(publishedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<StorefrontPagePatch>(
        targetType: 'StorefrontPagePatch',
        violations: violations,
      );
    }
    return BoundaryOk<StorefrontPagePatch>(
      StorefrontPagePatch(
        slug: slugValue ?? const PatchValue<String>.unchanged(),
        title: titleValue ?? const PatchValue<String>.unchanged(),
        body: bodyValue ?? const PatchValue<String>.unchanged(),
        publishedAt: publishedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class StorefrontPageMockData {
  StorefrontPageMockData._();

  static StorefrontPage single({int seed = 0, int depth = 0}) {
    return StorefrontPage.fromTrusted(
      slug: 'slug-${seed}',
      title: 'title-${seed}',
      body: 'body-${seed}',
      publishedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 601)),
    );
  }

  static StorefrontPage? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StorefrontPage> list({int count = 10}) {
    return List<StorefrontPage>.generate(count, (index) => single(seed: index));
  }

  static StorefrontPagePatch samplePatch() {
    var patch = StorefrontPagePatch();
    patch = patch.withSlug('slug-${0}');
    patch = patch.withTitle('title-${0}');
    patch = patch.withBody('body-${0}');
    patch = patch.withPublishedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 601)),
    );
    return patch;
  }
}

class StorefrontPageWireFixtures {
  StorefrontPageWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StorefrontPageMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('title'));
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('body'));
    maps.add(Map<String, Object?>.of(base)..['body'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('publishedAt'));
    maps.add(Map<String, Object?>.of(base)..['publishedAt'] = 'not-a-datetime');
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

/// Typed lenses over [StorefrontPage] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StorefrontPage.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StorefrontPageLenses {
  const StorefrontPageLenses();

  ZorphyLens<StorefrontPage, String> get slug =>
      const ZorphyLens<StorefrontPage, String>(
        path: StorefrontPage.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(StorefrontPage root) => root.slug;

  static StorefrontPage _setSlug(StorefrontPage root, String value) =>
      root.copyWith(slug: value);

  ZorphyLens<StorefrontPage, String> get title =>
      const ZorphyLens<StorefrontPage, String>(
        path: StorefrontPage.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(StorefrontPage root) => root.title;

  static StorefrontPage _setTitle(StorefrontPage root, String value) =>
      root.copyWith(title: value);

  ZorphyLens<StorefrontPage, String> get body =>
      const ZorphyLens<StorefrontPage, String>(
        path: StorefrontPage.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static String _getBody(StorefrontPage root) => root.body;

  static StorefrontPage _setBody(StorefrontPage root, String value) =>
      root.copyWith(body: value);

  ZorphyLens<StorefrontPage, DateTime> get publishedAt =>
      const ZorphyLens<StorefrontPage, DateTime>(
        path: StorefrontPage.publishedAtPointer,
        get: _getPublishedAt,
        set: _setPublishedAt,
      );

  static DateTime _getPublishedAt(StorefrontPage root) => root.publishedAt;

  static StorefrontPage _setPublishedAt(StorefrontPage root, DateTime value) =>
      root.copyWith(publishedAt: value);
}

/// Typed field descriptors over [StorefrontPage] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StorefrontPageFields.all`.
abstract final class StorefrontPageFields {
  static const ZorphyField<StorefrontPage, String> slug =
      ZorphyField<StorefrontPage, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: StorefrontPage.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<StorefrontPage, String> title =
      ZorphyField<StorefrontPage, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: StorefrontPage.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<StorefrontPage, String> body =
      ZorphyField<StorefrontPage, String>(
        name: 'body',
        jsonKey: 'body',
        pointer: StorefrontPage.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static const ZorphyField<StorefrontPage, DateTime> publishedAt =
      ZorphyField<StorefrontPage, DateTime>(
        name: 'publishedAt',
        jsonKey: 'publishedAt',
        pointer: StorefrontPage.publishedAtPointer,
        get: _getPublishedAt,
        set: _setPublishedAt,
      );

  static final List<ZorphyField<StorefrontPage, Object?>> all =
      List.unmodifiable([
        slug.asObject,
        title.asObject,
        body.asObject,
        publishedAt.asObject,
      ]);

  static String _getSlug(StorefrontPage root) => root.slug;

  static StorefrontPage _setSlug(StorefrontPage root, String value) =>
      root.copyWith(slug: value);

  static String _getTitle(StorefrontPage root) => root.title;

  static StorefrontPage _setTitle(StorefrontPage root, String value) =>
      root.copyWith(title: value);

  static String _getBody(StorefrontPage root) => root.body;

  static StorefrontPage _setBody(StorefrontPage root, String value) =>
      root.copyWith(body: value);

  static DateTime _getPublishedAt(StorefrontPage root) => root.publishedAt;

  static StorefrontPage _setPublishedAt(StorefrontPage root, DateTime value) =>
      root.copyWith(publishedAt: value);
}

/// The reflection-free descriptor for [StorefrontPage] (issue #251).
final class _StorefrontPageDescriptor
    implements
        ZorphySingleKeyDescriptor<StorefrontPage>,
        ZorphyPatchWireDecodable<StorefrontPage>,
        ZorphyKeyMapDigestible<StorefrontPage>,
        ZorphySingleKeyDigestible<StorefrontPage> {
  const _StorefrontPageDescriptor._();

  String get typeName {
    return 'StorefrontPage';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<StorefrontPage, Object?>> get principalKeyFields {
    return [
      Field<StorefrontPage, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
    ];
  }

  Field<StorefrontPage, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(StorefrontPage entity) {
    return <String, Object?>{'slug': entity.slug};
  }

  ZorphyBoundaryResult<void> validateKey(StorefrontPage entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'StorefrontPage',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(StorefrontPage entity) {
    return _keySegment('slug', entity.slug);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'slug', 'expected String');
    }
    return _keySegment('slug', key);
  }

  Object? keyComponent(StorefrontPage entity, String field) {
    switch (field) {
      case 'slug':
        return entity.slug;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['slug'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: StorefrontPage.slugPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'StorefrontPage',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<StorefrontPage, Object?>> get fields {
    return [
      Field<StorefrontPage, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      Field<StorefrontPage, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String),
      ),
      Field<StorefrontPage, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value as String),
      ),
      Field<StorefrontPage, Object?>(
        'publishedAt',
        (entity) => entity.publishedAt,
        (entity, value) => entity.copyWith(publishedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<StorefrontPage>> get indexes {
    return const <ZorphyIndex<StorefrontPage>>[];
  }

  ZorphyPatch<StorefrontPage> diff(
    StorefrontPage previous,
    StorefrontPage next,
  ) {
    return StorefrontPagePatch.diff(previous, next);
  }

  StorefrontPage applyPatch(
    StorefrontPage entity,
    ZorphyPatch<StorefrontPage> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(StorefrontPage entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StorefrontPage> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StorefrontPage.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<StorefrontPage>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return StorefrontPagePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<StorefrontPage>>>(
          (value) => BoundaryOk<ZorphyPatch<StorefrontPage>>(value),
          (error) => BoundaryErr<ZorphyPatch<StorefrontPage>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('slug', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(StorefrontPage entity) {
    return entity.slug;
  }

  Field<StorefrontPage, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<StorefrontPage> a,
    ZorphyPatch<StorefrontPage> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<StorefrontPage> composePatches(
    ZorphyPatch<StorefrontPage> base,
    ZorphyPatch<StorefrontPage> next,
  ) {
    return base.compose(next);
  }
}
