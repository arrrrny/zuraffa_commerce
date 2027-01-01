// dart format width=80
part of 'media_asset.dart';

// ignore_for_file: type=lint
typedef MediaAssetKey = ({String bucket, String objectKey});

final class MediaAsset
    implements ZorphyEntityBase<MediaAssetKey>, ZorphyBoundedWireEncodable {
  const MediaAsset.fromTrusted({
    required this.bucket,
    required this.objectKey,
    required this.contentType,
    required this.checksum,
    required this.ownerTenantId,
    required this.kind,
  });

  final String bucket;

  final String objectKey;

  final String contentType;

  final String checksum;

  final String ownerTenantId;

  final String kind;

  static const MediaAssetLenses lenses = MediaAssetLenses();

  static const ZorphyCompositeKeyDescriptor<MediaAsset, MediaAssetKey>
  descriptor = _MediaAssetDescriptor._();

  static const String bucketPointer = '/bucket';

  static const String objectKeyPointer = '/objectKey';

  static const String contentTypePointer = '/contentType';

  static const String checksumPointer = '/checksum';

  static const String ownerTenantIdPointer = '/ownerTenantId';

  static const String kindPointer = '/kind';

  MediaAssetCopyWith get copyWith => _MediaAssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MediaAsset &&
        this.bucket == other.bucket &&
        this.objectKey == other.objectKey &&
        this.contentType == other.contentType &&
        this.checksum == other.checksum &&
        this.ownerTenantId == other.ownerTenantId &&
        this.kind == other.kind;
  }

  @override
  int get hashCode => Object.hashAll([
    bucket,
    objectKey,
    contentType,
    checksum,
    ownerTenantId,
    kind,
  ]);

  @override
  String toString() =>
      'MediaAsset(bucket: ${bucket}, objectKey: ${objectKey}, contentType: ${contentType}, checksum: ${checksum}, ownerTenantId: ${ownerTenantId}, kind: ${kind})';

  MediaAssetKey get principalKey => (bucket: bucket, objectKey: objectKey);

  static ZorphyBoundaryResult<MediaAsset> fromWire(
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
      return BoundaryErr<MediaAsset>(
        targetType: 'MediaAsset',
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
          'bucket',
          'objectKey',
          'contentType',
          'checksum',
          'ownerTenantId',
          'kind',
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
    final Object? raw_bucket = rawMap['bucket'];
    final String? _bucket = _boundaryAs<String>(
      raw_bucket,
      bucketPointer,
      violations,
    );
    final Object? raw_objectKey = rawMap['objectKey'];
    final String? _objectKey = _boundaryAs<String>(
      raw_objectKey,
      objectKeyPointer,
      violations,
    );
    final Object? raw_contentType = rawMap['contentType'];
    final String? _contentType = _boundaryAs<String>(
      raw_contentType,
      contentTypePointer,
      violations,
    );
    final Object? raw_checksum = rawMap['checksum'];
    final String? _checksum = _boundaryAs<String>(
      raw_checksum,
      checksumPointer,
      violations,
    );
    final Object? raw_ownerTenantId = rawMap['ownerTenantId'];
    final String? _ownerTenantId = _boundaryAs<String>(
      raw_ownerTenantId,
      ownerTenantIdPointer,
      violations,
    );
    final Object? raw_kind = rawMap['kind'];
    final String? _kind = _boundaryAs<String>(
      raw_kind,
      kindPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<MediaAsset>(
        targetType: 'MediaAsset',
        violations: violations,
      );
    }
    return BoundaryOk<MediaAsset>(
      MediaAsset.fromTrusted(
        bucket: _bucket!,
        objectKey: _objectKey!,
        contentType: _contentType!,
        checksum: _checksum!,
        ownerTenantId: _ownerTenantId!,
        kind: _kind!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding MediaAsset',
      );
    }
    final map = <String, Object?>{};
    map['bucket'] = this.bucket;
    map['objectKey'] = this.objectKey;
    map['contentType'] = this.contentType;
    map['checksum'] = this.checksum;
    map['ownerTenantId'] = this.ownerTenantId;
    map['kind'] = this.kind;
    return map;
  }

  static ZorphyBoundaryResult<MediaAsset> fromJson(Map<String, dynamic> json) {
    return MediaAsset.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [MediaAsset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<MediaAsset, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      bucketPointer => ZorphyLens<MediaAsset, Object?>(
        path: bucketPointer,
        get: (root) => root.bucket,
        set: (root, value) => root.copyWith(bucket: value as String),
      ),
      objectKeyPointer => ZorphyLens<MediaAsset, Object?>(
        path: objectKeyPointer,
        get: (root) => root.objectKey,
        set: (root, value) => root.copyWith(objectKey: value as String),
      ),
      contentTypePointer => ZorphyLens<MediaAsset, Object?>(
        path: contentTypePointer,
        get: (root) => root.contentType,
        set: (root, value) => root.copyWith(contentType: value as String),
      ),
      checksumPointer => ZorphyLens<MediaAsset, Object?>(
        path: checksumPointer,
        get: (root) => root.checksum,
        set: (root, value) => root.copyWith(checksum: value as String),
      ),
      ownerTenantIdPointer => ZorphyLens<MediaAsset, Object?>(
        path: ownerTenantIdPointer,
        get: (root) => root.ownerTenantId,
        set: (root, value) => root.copyWith(ownerTenantId: value as String),
      ),
      kindPointer => ZorphyLens<MediaAsset, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) => root.copyWith(kind: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class MediaAssetCopyWith {
  MediaAsset call({
    String? bucket,
    String? objectKey,
    String? contentType,
    String? checksum,
    String? ownerTenantId,
    String? kind,
  });
}

final class _MediaAssetCopyWith implements MediaAssetCopyWith {
  const _MediaAssetCopyWith(this._value);

  final MediaAsset _value;

  @override
  MediaAsset call({
    Object? bucket,
    Object? objectKey,
    Object? contentType,
    Object? checksum,
    Object? ownerTenantId,
    Object? kind,
  }) {
    _value;
    return MediaAsset.fromTrusted(
      bucket: bucket == null ? _value.bucket : bucket as String,
      objectKey: objectKey == null ? _value.objectKey : objectKey as String,
      contentType: contentType == null
          ? _value.contentType
          : contentType as String,
      checksum: checksum == null ? _value.checksum : checksum as String,
      ownerTenantId: ownerTenantId == null
          ? _value.ownerTenantId
          : ownerTenantId as String,
      kind: kind == null ? _value.kind : kind as String,
    );
  }
}

final class MediaAssetPatch implements ZorphyPatch<MediaAsset> {
  MediaAssetPatch({
    PatchValue<String> bucket = const PatchValue.unchanged(),
    PatchValue<String> objectKey = const PatchValue.unchanged(),
    PatchValue<String> contentType = const PatchValue.unchanged(),
    PatchValue<String> checksum = const PatchValue.unchanged(),
    PatchValue<String> ownerTenantId = const PatchValue.unchanged(),
    PatchValue<String> kind = const PatchValue.unchanged(),
  }) : bucket = bucket,
       objectKey = objectKey,
       contentType = contentType,
       checksum = checksum,
       ownerTenantId = ownerTenantId,
       kind = kind;

  final PatchValue<String> bucket;

  final PatchValue<String> objectKey;

  final PatchValue<String> contentType;

  final PatchValue<String> checksum;

  final PatchValue<String> ownerTenantId;

  final PatchValue<String> kind;

  MediaAssetPatch withBucket(String value) {
    return MediaAssetPatch(
      bucket: PatchValue.set(value),
      objectKey: this.objectKey,
      contentType: this.contentType,
      checksum: this.checksum,
      ownerTenantId: this.ownerTenantId,
      kind: this.kind,
    );
  }

  MediaAssetPatch withObjectKey(String value) {
    return MediaAssetPatch(
      bucket: this.bucket,
      objectKey: PatchValue.set(value),
      contentType: this.contentType,
      checksum: this.checksum,
      ownerTenantId: this.ownerTenantId,
      kind: this.kind,
    );
  }

  MediaAssetPatch withContentType(String value) {
    return MediaAssetPatch(
      bucket: this.bucket,
      objectKey: this.objectKey,
      contentType: PatchValue.set(value),
      checksum: this.checksum,
      ownerTenantId: this.ownerTenantId,
      kind: this.kind,
    );
  }

  MediaAssetPatch withChecksum(String value) {
    return MediaAssetPatch(
      bucket: this.bucket,
      objectKey: this.objectKey,
      contentType: this.contentType,
      checksum: PatchValue.set(value),
      ownerTenantId: this.ownerTenantId,
      kind: this.kind,
    );
  }

  MediaAssetPatch withOwnerTenantId(String value) {
    return MediaAssetPatch(
      bucket: this.bucket,
      objectKey: this.objectKey,
      contentType: this.contentType,
      checksum: this.checksum,
      ownerTenantId: PatchValue.set(value),
      kind: this.kind,
    );
  }

  MediaAssetPatch withKind(String value) {
    return MediaAssetPatch(
      bucket: this.bucket,
      objectKey: this.objectKey,
      contentType: this.contentType,
      checksum: this.checksum,
      ownerTenantId: this.ownerTenantId,
      kind: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return bucket.isUnchanged &&
        objectKey.isUnchanged &&
        contentType.isUnchanged &&
        checksum.isUnchanged &&
        ownerTenantId.isUnchanged &&
        kind.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.bucket.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? MediaAsset.bucketPointer
            : '${MediaAsset.bucketPointer}$pointer',
      );
    }
    for (final pointer in this.objectKey.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? MediaAsset.objectKeyPointer
            : '${MediaAsset.objectKeyPointer}$pointer',
      );
    }
    for (final pointer in this.contentType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? MediaAsset.contentTypePointer
            : '${MediaAsset.contentTypePointer}$pointer',
      );
    }
    for (final pointer in this.checksum.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? MediaAsset.checksumPointer
            : '${MediaAsset.checksumPointer}$pointer',
      );
    }
    for (final pointer in this.ownerTenantId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? MediaAsset.ownerTenantIdPointer
            : '${MediaAsset.ownerTenantIdPointer}$pointer',
      );
    }
    for (final pointer in this.kind.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? MediaAsset.kindPointer
            : '${MediaAsset.kindPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  MediaAsset apply(covariant MediaAsset target) {
    if (isEmpty) return target;
    return target.copyWith(
      bucket: this.bucket.isUnchanged ? target.bucket : this.bucket.valueOrNull,
      objectKey: this.objectKey.isUnchanged
          ? target.objectKey
          : this.objectKey.valueOrNull,
      contentType: this.contentType.isUnchanged
          ? target.contentType
          : this.contentType.valueOrNull,
      checksum: this.checksum.isUnchanged
          ? target.checksum
          : this.checksum.valueOrNull,
      ownerTenantId: this.ownerTenantId.isUnchanged
          ? target.ownerTenantId
          : this.ownerTenantId.valueOrNull,
      kind: this.kind.isUnchanged ? target.kind : this.kind.valueOrNull,
    );
  }

  @override
  MediaAssetPatch compose(ZorphyPatch<MediaAsset> next) {
    if (next.isEmpty) return this;
    if (next is! MediaAssetPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'MediaAssetPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return MediaAssetPatch(
      bucket: next.bucket.isUnchanged ? this.bucket : next.bucket,
      objectKey: next.objectKey.isUnchanged ? this.objectKey : next.objectKey,
      contentType: next.contentType.isUnchanged
          ? this.contentType
          : next.contentType,
      checksum: next.checksum.isUnchanged ? this.checksum : next.checksum,
      ownerTenantId: next.ownerTenantId.isUnchanged
          ? this.ownerTenantId
          : next.ownerTenantId,
      kind: next.kind.isUnchanged ? this.kind : next.kind,
    );
  }

  @override
  MediaAssetPatch invert(MediaAsset before) {
    return MediaAssetPatch(
      bucket: this.bucket.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.bucket),
      objectKey: this.objectKey.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.objectKey),
      contentType: this.contentType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.contentType),
      checksum: this.checksum.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.checksum),
      ownerTenantId: this.ownerTenantId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.ownerTenantId),
      kind: this.kind.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.kind),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.bucket.isSet) wire['bucket'] = this.bucket.valueOrNull;
    if (this.objectKey.isSet) wire['objectKey'] = this.objectKey.valueOrNull;
    if (this.contentType.isSet)
      wire['contentType'] = this.contentType.valueOrNull;
    if (this.checksum.isSet) wire['checksum'] = this.checksum.valueOrNull;
    if (this.ownerTenantId.isSet)
      wire['ownerTenantId'] = this.ownerTenantId.valueOrNull;
    if (this.kind.isSet) wire['kind'] = this.kind.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'MediaAsset',
      'patchKind': 'MediaAsset',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static MediaAssetPatch diff(MediaAsset previous, MediaAsset next) {
    if (identical(previous, next)) return MediaAssetPatch();
    final patch_bucket = previous.bucket != next.bucket
        ? PatchValue<String>.set(next.bucket)
        : const PatchValue<String>.unchanged();
    final patch_objectKey = previous.objectKey != next.objectKey
        ? PatchValue<String>.set(next.objectKey)
        : const PatchValue<String>.unchanged();
    final patch_contentType = previous.contentType != next.contentType
        ? PatchValue<String>.set(next.contentType)
        : const PatchValue<String>.unchanged();
    final patch_checksum = previous.checksum != next.checksum
        ? PatchValue<String>.set(next.checksum)
        : const PatchValue<String>.unchanged();
    final patch_ownerTenantId = previous.ownerTenantId != next.ownerTenantId
        ? PatchValue<String>.set(next.ownerTenantId)
        : const PatchValue<String>.unchanged();
    final patch_kind = previous.kind != next.kind
        ? PatchValue<String>.set(next.kind)
        : const PatchValue<String>.unchanged();
    return MediaAssetPatch(
      bucket: patch_bucket,
      objectKey: patch_objectKey,
      contentType: patch_contentType,
      checksum: patch_checksum,
      ownerTenantId: patch_ownerTenantId,
      kind: patch_kind,
    );
  }

  static ZorphyBoundaryResult<MediaAssetPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? bucketValue;
    if (ops != null && ops.containsKey('bucket')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['bucket'],
        '$prefix/bucket',
        violations,
      );
      bucketValue = (() {
        final bucketDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/bucket',
          violations,
        );
        return bucketDecoded == null
            ? null
            : PatchValue<String>.set(bucketDecoded);
      })();
    }
    PatchValue<String>? objectKeyValue;
    if (ops != null && ops.containsKey('objectKey')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['objectKey'],
        '$prefix/objectKey',
        violations,
      );
      objectKeyValue = (() {
        final objectKeyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/objectKey',
          violations,
        );
        return objectKeyDecoded == null
            ? null
            : PatchValue<String>.set(objectKeyDecoded);
      })();
    }
    PatchValue<String>? contentTypeValue;
    if (ops != null && ops.containsKey('contentType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['contentType'],
        '$prefix/contentType',
        violations,
      );
      contentTypeValue = (() {
        final contentTypeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/contentType',
          violations,
        );
        return contentTypeDecoded == null
            ? null
            : PatchValue<String>.set(contentTypeDecoded);
      })();
    }
    PatchValue<String>? checksumValue;
    if (ops != null && ops.containsKey('checksum')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['checksum'],
        '$prefix/checksum',
        violations,
      );
      checksumValue = (() {
        final checksumDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/checksum',
          violations,
        );
        return checksumDecoded == null
            ? null
            : PatchValue<String>.set(checksumDecoded);
      })();
    }
    PatchValue<String>? ownerTenantIdValue;
    if (ops != null && ops.containsKey('ownerTenantId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['ownerTenantId'],
        '$prefix/ownerTenantId',
        violations,
      );
      ownerTenantIdValue = (() {
        final ownerTenantIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/ownerTenantId',
          violations,
        );
        return ownerTenantIdDecoded == null
            ? null
            : PatchValue<String>.set(ownerTenantIdDecoded);
      })();
    }
    PatchValue<String>? kindValue;
    if (ops != null && ops.containsKey('kind')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['kind'],
        '$prefix/kind',
        violations,
      );
      kindValue = (() {
        final kindDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/kind',
          violations,
        );
        return kindDecoded == null ? null : PatchValue<String>.set(kindDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<MediaAssetPatch>(
        targetType: 'MediaAssetPatch',
        violations: violations,
      );
    }
    return BoundaryOk<MediaAssetPatch>(
      MediaAssetPatch(
        bucket: bucketValue ?? const PatchValue<String>.unchanged(),
        objectKey: objectKeyValue ?? const PatchValue<String>.unchanged(),
        contentType: contentTypeValue ?? const PatchValue<String>.unchanged(),
        checksum: checksumValue ?? const PatchValue<String>.unchanged(),
        ownerTenantId:
            ownerTenantIdValue ?? const PatchValue<String>.unchanged(),
        kind: kindValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class MediaAssetMockData {
  MediaAssetMockData._();

  static MediaAsset single({int seed = 0, int depth = 0, MediaAssetKey? key}) {
    return MediaAsset.fromTrusted(
      bucket: key != null ? key.bucket : 'bucket-${seed}',
      objectKey: key != null ? key.objectKey : 'objectkey-${seed}',
      contentType: 'contenttype-${seed}',
      checksum: 'checksum-${seed}',
      ownerTenantId: 'ownertenantid-${seed}',
      kind: 'kind-${seed}',
    );
  }

  static MediaAsset? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<MediaAsset> list({int count = 10}) {
    return List<MediaAsset>.generate(count, (index) => single(seed: index));
  }

  static MediaAssetPatch samplePatch() {
    var patch = MediaAssetPatch();
    patch = patch.withBucket('bucket-${0}');
    patch = patch.withObjectKey('objectkey-${0}');
    patch = patch.withContentType('contenttype-${0}');
    patch = patch.withChecksum('checksum-${0}');
    patch = patch.withOwnerTenantId('ownertenantid-${0}');
    patch = patch.withKind('kind-${0}');
    return patch;
  }
}

class MediaAssetWireFixtures {
  MediaAssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return MediaAssetMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('bucket'));
    maps.add(Map<String, Object?>.of(base)..['bucket'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('objectKey'));
    maps.add(Map<String, Object?>.of(base)..['objectKey'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('contentType'));
    maps.add(Map<String, Object?>.of(base)..['contentType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('checksum'));
    maps.add(Map<String, Object?>.of(base)..['checksum'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('ownerTenantId'));
    maps.add(Map<String, Object?>.of(base)..['ownerTenantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('kind'));
    maps.add(Map<String, Object?>.of(base)..['kind'] = 12345);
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

/// Typed lenses over [MediaAsset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `MediaAsset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class MediaAssetLenses {
  const MediaAssetLenses();

  ZorphyLens<MediaAsset, String> get bucket =>
      const ZorphyLens<MediaAsset, String>(
        path: MediaAsset.bucketPointer,
        get: _getBucket,
        set: _setBucket,
      );

  static String _getBucket(MediaAsset root) => root.bucket;

  static MediaAsset _setBucket(MediaAsset root, String value) =>
      root.copyWith(bucket: value);

  ZorphyLens<MediaAsset, String> get objectKey =>
      const ZorphyLens<MediaAsset, String>(
        path: MediaAsset.objectKeyPointer,
        get: _getObjectKey,
        set: _setObjectKey,
      );

  static String _getObjectKey(MediaAsset root) => root.objectKey;

  static MediaAsset _setObjectKey(MediaAsset root, String value) =>
      root.copyWith(objectKey: value);

  ZorphyLens<MediaAsset, String> get contentType =>
      const ZorphyLens<MediaAsset, String>(
        path: MediaAsset.contentTypePointer,
        get: _getContentType,
        set: _setContentType,
      );

  static String _getContentType(MediaAsset root) => root.contentType;

  static MediaAsset _setContentType(MediaAsset root, String value) =>
      root.copyWith(contentType: value);

  ZorphyLens<MediaAsset, String> get checksum =>
      const ZorphyLens<MediaAsset, String>(
        path: MediaAsset.checksumPointer,
        get: _getChecksum,
        set: _setChecksum,
      );

  static String _getChecksum(MediaAsset root) => root.checksum;

  static MediaAsset _setChecksum(MediaAsset root, String value) =>
      root.copyWith(checksum: value);

  ZorphyLens<MediaAsset, String> get ownerTenantId =>
      const ZorphyLens<MediaAsset, String>(
        path: MediaAsset.ownerTenantIdPointer,
        get: _getOwnerTenantId,
        set: _setOwnerTenantId,
      );

  static String _getOwnerTenantId(MediaAsset root) => root.ownerTenantId;

  static MediaAsset _setOwnerTenantId(MediaAsset root, String value) =>
      root.copyWith(ownerTenantId: value);

  ZorphyLens<MediaAsset, String> get kind =>
      const ZorphyLens<MediaAsset, String>(
        path: MediaAsset.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static String _getKind(MediaAsset root) => root.kind;

  static MediaAsset _setKind(MediaAsset root, String value) =>
      root.copyWith(kind: value);
}

/// Typed field descriptors over [MediaAsset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `MediaAssetFields.all`.
abstract final class MediaAssetFields {
  static const ZorphyField<MediaAsset, String> bucket =
      ZorphyField<MediaAsset, String>(
        name: 'bucket',
        jsonKey: 'bucket',
        pointer: MediaAsset.bucketPointer,
        get: _getBucket,
        set: _setBucket,
      );

  static const ZorphyField<MediaAsset, String> objectKey =
      ZorphyField<MediaAsset, String>(
        name: 'objectKey',
        jsonKey: 'objectKey',
        pointer: MediaAsset.objectKeyPointer,
        get: _getObjectKey,
        set: _setObjectKey,
      );

  static const ZorphyField<MediaAsset, String> contentType =
      ZorphyField<MediaAsset, String>(
        name: 'contentType',
        jsonKey: 'contentType',
        pointer: MediaAsset.contentTypePointer,
        get: _getContentType,
        set: _setContentType,
      );

  static const ZorphyField<MediaAsset, String> checksum =
      ZorphyField<MediaAsset, String>(
        name: 'checksum',
        jsonKey: 'checksum',
        pointer: MediaAsset.checksumPointer,
        get: _getChecksum,
        set: _setChecksum,
      );

  static const ZorphyField<MediaAsset, String> ownerTenantId =
      ZorphyField<MediaAsset, String>(
        name: 'ownerTenantId',
        jsonKey: 'ownerTenantId',
        pointer: MediaAsset.ownerTenantIdPointer,
        get: _getOwnerTenantId,
        set: _setOwnerTenantId,
      );

  static const ZorphyField<MediaAsset, String> kind =
      ZorphyField<MediaAsset, String>(
        name: 'kind',
        jsonKey: 'kind',
        pointer: MediaAsset.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static final List<ZorphyField<MediaAsset, Object?>> all = List.unmodifiable([
    bucket.asObject,
    objectKey.asObject,
    contentType.asObject,
    checksum.asObject,
    ownerTenantId.asObject,
    kind.asObject,
  ]);

  static const MediaAssetKeyField key = MediaAssetKeyField();

  static String _getBucket(MediaAsset root) => root.bucket;

  static MediaAsset _setBucket(MediaAsset root, String value) =>
      root.copyWith(bucket: value);

  static String _getObjectKey(MediaAsset root) => root.objectKey;

  static MediaAsset _setObjectKey(MediaAsset root, String value) =>
      root.copyWith(objectKey: value);

  static String _getContentType(MediaAsset root) => root.contentType;

  static MediaAsset _setContentType(MediaAsset root, String value) =>
      root.copyWith(contentType: value);

  static String _getChecksum(MediaAsset root) => root.checksum;

  static MediaAsset _setChecksum(MediaAsset root, String value) =>
      root.copyWith(checksum: value);

  static String _getOwnerTenantId(MediaAsset root) => root.ownerTenantId;

  static MediaAsset _setOwnerTenantId(MediaAsset root, String value) =>
      root.copyWith(ownerTenantId: value);

  static String _getKind(MediaAsset root) => root.kind;

  static MediaAsset _setKind(MediaAsset root, String value) =>
      root.copyWith(kind: value);
}

/// The composite principal-key field of [MediaAsset]
/// (zorphy#997).
final class MediaAssetKeyField {
  const MediaAssetKeyField();

  ZorphyFilter<MediaAsset> equals({
    required String bucket,
    required String objectKey,
  }) {
    return ZorphyAnd<MediaAsset>(<ZorphyFilter<MediaAsset>>[
      MediaAssetFields.bucket.equals(bucket),
      MediaAssetFields.objectKey.equals(objectKey),
    ]);
  }

  ZorphyFilter<MediaAsset> isIn(Iterable<MediaAssetKey> keys) {
    return ZorphyOr<MediaAsset>([
      for (final key in keys)
        equals(bucket: key.bucket, objectKey: key.objectKey),
    ]);
  }

  ZorphyKeySort<MediaAsset> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<MediaAsset>(
      components: [
        MediaAssetFields.bucket.asObject,
        MediaAssetFields.objectKey.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<MediaAsset> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<MediaAsset>(
      components: [
        MediaAssetFields.bucket.asObject,
        MediaAssetFields.objectKey.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [MediaAsset] (issue #251).
final class _MediaAssetDescriptor
    implements
        ZorphyCompositeKeyDescriptor<MediaAsset, MediaAssetKey>,
        ZorphyPatchWireDecodable<MediaAsset>,
        ZorphyKeyMapDigestible<MediaAsset>,
        ZorphyCompositeKeyDigestible<MediaAsset, MediaAssetKey> {
  const _MediaAssetDescriptor._();

  String get typeName {
    return 'MediaAsset';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<MediaAsset, Object?>> get principalKeyFields {
    return [
      Field<MediaAsset, Object?>(
        'bucket',
        (entity) => entity.bucket,
        (entity, value) => entity.copyWith(bucket: value as String),
      ),
      Field<MediaAsset, Object?>(
        'objectKey',
        (entity) => entity.objectKey,
        (entity, value) => entity.copyWith(objectKey: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(MediaAsset entity) {
    return <String, Object?>{
      'bucket': entity.bucket,
      'objectKey': entity.objectKey,
    };
  }

  ZorphyBoundaryResult<void> validateKey(MediaAsset entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'MediaAsset',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(MediaAsset entity) {
    return _keySegment('bucket', entity.bucket) +
        _keySegment('objectKey', entity.objectKey);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(MediaAssetKey key) {
    return _keySegment('bucket', key.bucket) +
        _keySegment('objectKey', key.objectKey);
  }

  Object? keyComponent(MediaAsset entity, String field) {
    switch (field) {
      case 'bucket':
        return entity.bucket;
      case 'objectKey':
        return entity.objectKey;
    }
    return null;
  }

  ZorphyBoundaryResult<MediaAssetKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['bucket'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: MediaAsset.bucketPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['objectKey'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: MediaAsset.objectKeyPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'MediaAsset',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((bucket: c0 as String, objectKey: c1 as String));
  }

  List<Field<MediaAsset, Object?>> get fields {
    return [
      Field<MediaAsset, Object?>(
        'bucket',
        (entity) => entity.bucket,
        (entity, value) => entity.copyWith(bucket: value as String),
      ),
      Field<MediaAsset, Object?>(
        'objectKey',
        (entity) => entity.objectKey,
        (entity, value) => entity.copyWith(objectKey: value as String),
      ),
      Field<MediaAsset, Object?>(
        'contentType',
        (entity) => entity.contentType,
        (entity, value) => entity.copyWith(contentType: value as String),
      ),
      Field<MediaAsset, Object?>(
        'checksum',
        (entity) => entity.checksum,
        (entity, value) => entity.copyWith(checksum: value as String),
      ),
      Field<MediaAsset, Object?>(
        'ownerTenantId',
        (entity) => entity.ownerTenantId,
        (entity, value) => entity.copyWith(ownerTenantId: value as String),
      ),
      Field<MediaAsset, Object?>(
        'kind',
        (entity) => entity.kind,
        (entity, value) => entity.copyWith(kind: value as String),
      ),
    ];
  }

  List<ZorphyIndex<MediaAsset>> get indexes {
    return const <ZorphyIndex<MediaAsset>>[];
  }

  ZorphyPatch<MediaAsset> diff(MediaAsset previous, MediaAsset next) {
    return MediaAssetPatch.diff(previous, next);
  }

  MediaAsset applyPatch(MediaAsset entity, ZorphyPatch<MediaAsset> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(MediaAsset entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<MediaAsset> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return MediaAsset.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<MediaAsset>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return MediaAssetPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<MediaAsset>>>(
          (value) => BoundaryOk<ZorphyPatch<MediaAsset>>(value),
          (error) => BoundaryErr<ZorphyPatch<MediaAsset>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('bucket', value.bucket) +
            _keySegment('objectKey', value.objectKey),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<MediaAsset, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<MediaAsset> a,
    ZorphyPatch<MediaAsset> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<MediaAsset> composePatches(
    ZorphyPatch<MediaAsset> base,
    ZorphyPatch<MediaAsset> next,
  ) {
    return base.compose(next);
  }
}
