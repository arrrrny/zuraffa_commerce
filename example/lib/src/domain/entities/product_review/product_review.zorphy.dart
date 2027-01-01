// dart format width=80
part of 'product_review.dart';

// ignore_for_file: type=lint
typedef ProductReviewKey = ({String productKey, String reviewId});

final class ProductReview
    implements ZorphyEntityBase<ProductReviewKey>, ZorphyBoundedWireEncodable {
  const ProductReview.fromTrusted({
    required this.productKey,
    required this.reviewId,
    required this.rating,
    required this.body,
    required this.author,
    required this.createdAt,
  });

  final String productKey;

  final String reviewId;

  final int rating;

  final String body;

  final String author;

  final DateTime createdAt;

  static const ProductReviewLenses lenses = ProductReviewLenses();

  static const ZorphyCompositeKeyDescriptor<ProductReview, ProductReviewKey>
  descriptor = _ProductReviewDescriptor._();

  static const String productKeyPointer = '/productKey';

  static const String reviewIdPointer = '/reviewId';

  static const String ratingPointer = '/rating';

  static const String bodyPointer = '/body';

  static const String authorPointer = '/author';

  static const String createdAtPointer = '/createdAt';

  ProductReviewCopyWith get copyWith => _ProductReviewCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductReview &&
        this.productKey == other.productKey &&
        this.reviewId == other.reviewId &&
        this.rating == other.rating &&
        this.body == other.body &&
        this.author == other.author &&
        this.createdAt == other.createdAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([productKey, reviewId, rating, body, author, createdAt]);

  @override
  String toString() =>
      'ProductReview(productKey: ${productKey}, reviewId: ${reviewId}, rating: ${rating}, body: ${body}, author: ${author}, createdAt: ${createdAt})';

  ProductReviewKey get principalKey =>
      (productKey: productKey, reviewId: reviewId);

  static ZorphyBoundaryResult<ProductReview> fromWire(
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
      return BoundaryErr<ProductReview>(
        targetType: 'ProductReview',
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
          'productKey',
          'reviewId',
          'rating',
          'body',
          'author',
          'createdAt',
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
    final Object? raw_productKey = rawMap['productKey'];
    final String? _productKey = _boundaryAs<String>(
      raw_productKey,
      productKeyPointer,
      violations,
    );
    final Object? raw_reviewId = rawMap['reviewId'];
    final String? _reviewId = _boundaryAs<String>(
      raw_reviewId,
      reviewIdPointer,
      violations,
    );
    final Object? raw_rating = rawMap['rating'];
    final int? _rating = _boundaryAs<int>(
      raw_rating,
      ratingPointer,
      violations,
    );
    final Object? raw_body = rawMap['body'];
    final String? _body = _boundaryAs<String>(
      raw_body,
      bodyPointer,
      violations,
    );
    final Object? raw_author = rawMap['author'];
    final String? _author = _boundaryAs<String>(
      raw_author,
      authorPointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductReview>(
        targetType: 'ProductReview',
        violations: violations,
      );
    }
    return BoundaryOk<ProductReview>(
      ProductReview.fromTrusted(
        productKey: _productKey!,
        reviewId: _reviewId!,
        rating: _rating!,
        body: _body!,
        author: _author!,
        createdAt: _createdAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductReview',
      );
    }
    final map = <String, Object?>{};
    map['productKey'] = this.productKey;
    map['reviewId'] = this.reviewId;
    map['rating'] = this.rating;
    map['body'] = this.body;
    map['author'] = this.author;
    map['createdAt'] = this.createdAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ProductReview> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductReview.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductReview].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductReview, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      productKeyPointer => ZorphyLens<ProductReview, Object?>(
        path: productKeyPointer,
        get: (root) => root.productKey,
        set: (root, value) => root.copyWith(productKey: value as String),
      ),
      reviewIdPointer => ZorphyLens<ProductReview, Object?>(
        path: reviewIdPointer,
        get: (root) => root.reviewId,
        set: (root, value) => root.copyWith(reviewId: value as String),
      ),
      ratingPointer => ZorphyLens<ProductReview, Object?>(
        path: ratingPointer,
        get: (root) => root.rating,
        set: (root, value) => root.copyWith(rating: value as int),
      ),
      bodyPointer => ZorphyLens<ProductReview, Object?>(
        path: bodyPointer,
        get: (root) => root.body,
        set: (root, value) => root.copyWith(body: value as String),
      ),
      authorPointer => ZorphyLens<ProductReview, Object?>(
        path: authorPointer,
        get: (root) => root.author,
        set: (root, value) => root.copyWith(author: value as String),
      ),
      createdAtPointer => ZorphyLens<ProductReview, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductReviewCopyWith {
  ProductReview call({
    String? productKey,
    String? reviewId,
    int? rating,
    String? body,
    String? author,
    DateTime? createdAt,
  });
}

final class _ProductReviewCopyWith implements ProductReviewCopyWith {
  const _ProductReviewCopyWith(this._value);

  final ProductReview _value;

  @override
  ProductReview call({
    Object? productKey,
    Object? reviewId,
    Object? rating,
    Object? body,
    Object? author,
    Object? createdAt,
  }) {
    _value;
    return ProductReview.fromTrusted(
      productKey: productKey == null ? _value.productKey : productKey as String,
      reviewId: reviewId == null ? _value.reviewId : reviewId as String,
      rating: rating == null ? _value.rating : rating as int,
      body: body == null ? _value.body : body as String,
      author: author == null ? _value.author : author as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
    );
  }
}

final class ProductReviewPatch implements ZorphyPatch<ProductReview> {
  ProductReviewPatch({
    PatchValue<String> productKey = const PatchValue.unchanged(),
    PatchValue<String> reviewId = const PatchValue.unchanged(),
    PatchValue<int> rating = const PatchValue.unchanged(),
    PatchValue<String> body = const PatchValue.unchanged(),
    PatchValue<String> author = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
  }) : productKey = productKey,
       reviewId = reviewId,
       rating = rating,
       body = body,
       author = author,
       createdAt = createdAt;

  final PatchValue<String> productKey;

  final PatchValue<String> reviewId;

  final PatchValue<int> rating;

  final PatchValue<String> body;

  final PatchValue<String> author;

  final PatchValue<DateTime> createdAt;

  ProductReviewPatch withProductKey(String value) {
    return ProductReviewPatch(
      productKey: PatchValue.set(value),
      reviewId: this.reviewId,
      rating: this.rating,
      body: this.body,
      author: this.author,
      createdAt: this.createdAt,
    );
  }

  ProductReviewPatch withReviewId(String value) {
    return ProductReviewPatch(
      productKey: this.productKey,
      reviewId: PatchValue.set(value),
      rating: this.rating,
      body: this.body,
      author: this.author,
      createdAt: this.createdAt,
    );
  }

  ProductReviewPatch withRating(int value) {
    return ProductReviewPatch(
      productKey: this.productKey,
      reviewId: this.reviewId,
      rating: PatchValue.set(value),
      body: this.body,
      author: this.author,
      createdAt: this.createdAt,
    );
  }

  ProductReviewPatch withBody(String value) {
    return ProductReviewPatch(
      productKey: this.productKey,
      reviewId: this.reviewId,
      rating: this.rating,
      body: PatchValue.set(value),
      author: this.author,
      createdAt: this.createdAt,
    );
  }

  ProductReviewPatch withAuthor(String value) {
    return ProductReviewPatch(
      productKey: this.productKey,
      reviewId: this.reviewId,
      rating: this.rating,
      body: this.body,
      author: PatchValue.set(value),
      createdAt: this.createdAt,
    );
  }

  ProductReviewPatch withCreatedAt(DateTime value) {
    return ProductReviewPatch(
      productKey: this.productKey,
      reviewId: this.reviewId,
      rating: this.rating,
      body: this.body,
      author: this.author,
      createdAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return productKey.isUnchanged &&
        reviewId.isUnchanged &&
        rating.isUnchanged &&
        body.isUnchanged &&
        author.isUnchanged &&
        createdAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.productKey.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductReview.productKeyPointer
            : '${ProductReview.productKeyPointer}$pointer',
      );
    }
    for (final pointer in this.reviewId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductReview.reviewIdPointer
            : '${ProductReview.reviewIdPointer}$pointer',
      );
    }
    for (final pointer in this.rating.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductReview.ratingPointer
            : '${ProductReview.ratingPointer}$pointer',
      );
    }
    for (final pointer in this.body.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductReview.bodyPointer
            : '${ProductReview.bodyPointer}$pointer',
      );
    }
    for (final pointer in this.author.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductReview.authorPointer
            : '${ProductReview.authorPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductReview.createdAtPointer
            : '${ProductReview.createdAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProductReview apply(covariant ProductReview target) {
    if (isEmpty) return target;
    return target.copyWith(
      productKey: this.productKey.isUnchanged
          ? target.productKey
          : this.productKey.valueOrNull,
      reviewId: this.reviewId.isUnchanged
          ? target.reviewId
          : this.reviewId.valueOrNull,
      rating: this.rating.isUnchanged ? target.rating : this.rating.valueOrNull,
      body: this.body.isUnchanged ? target.body : this.body.valueOrNull,
      author: this.author.isUnchanged ? target.author : this.author.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
    );
  }

  @override
  ProductReviewPatch compose(ZorphyPatch<ProductReview> next) {
    if (next.isEmpty) return this;
    if (next is! ProductReviewPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductReviewPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductReviewPatch(
      productKey: next.productKey.isUnchanged
          ? this.productKey
          : next.productKey,
      reviewId: next.reviewId.isUnchanged ? this.reviewId : next.reviewId,
      rating: next.rating.isUnchanged ? this.rating : next.rating,
      body: next.body.isUnchanged ? this.body : next.body,
      author: next.author.isUnchanged ? this.author : next.author,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
    );
  }

  @override
  ProductReviewPatch invert(ProductReview before) {
    return ProductReviewPatch(
      productKey: this.productKey.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.productKey),
      reviewId: this.reviewId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.reviewId),
      rating: this.rating.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.rating),
      body: this.body.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.body),
      author: this.author.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.author),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.productKey.isSet) wire['productKey'] = this.productKey.valueOrNull;
    if (this.reviewId.isSet) wire['reviewId'] = this.reviewId.valueOrNull;
    if (this.rating.isSet) wire['rating'] = this.rating.valueOrNull;
    if (this.body.isSet) wire['body'] = this.body.valueOrNull;
    if (this.author.isSet) wire['author'] = this.author.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProductReview',
      'patchKind': 'ProductReview',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductReviewPatch diff(ProductReview previous, ProductReview next) {
    if (identical(previous, next)) return ProductReviewPatch();
    final patch_productKey = previous.productKey != next.productKey
        ? PatchValue<String>.set(next.productKey)
        : const PatchValue<String>.unchanged();
    final patch_reviewId = previous.reviewId != next.reviewId
        ? PatchValue<String>.set(next.reviewId)
        : const PatchValue<String>.unchanged();
    final patch_rating = previous.rating != next.rating
        ? PatchValue<int>.set(next.rating)
        : const PatchValue<int>.unchanged();
    final patch_body = previous.body != next.body
        ? PatchValue<String>.set(next.body)
        : const PatchValue<String>.unchanged();
    final patch_author = previous.author != next.author
        ? PatchValue<String>.set(next.author)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    return ProductReviewPatch(
      productKey: patch_productKey,
      reviewId: patch_reviewId,
      rating: patch_rating,
      body: patch_body,
      author: patch_author,
      createdAt: patch_createdAt,
    );
  }

  static ZorphyBoundaryResult<ProductReviewPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? productKeyValue;
    if (ops != null && ops.containsKey('productKey')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['productKey'],
        '$prefix/productKey',
        violations,
      );
      productKeyValue = (() {
        final productKeyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/productKey',
          violations,
        );
        return productKeyDecoded == null
            ? null
            : PatchValue<String>.set(productKeyDecoded);
      })();
    }
    PatchValue<String>? reviewIdValue;
    if (ops != null && ops.containsKey('reviewId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['reviewId'],
        '$prefix/reviewId',
        violations,
      );
      reviewIdValue = (() {
        final reviewIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/reviewId',
          violations,
        );
        return reviewIdDecoded == null
            ? null
            : PatchValue<String>.set(reviewIdDecoded);
      })();
    }
    PatchValue<int>? ratingValue;
    if (ops != null && ops.containsKey('rating')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['rating'],
        '$prefix/rating',
        violations,
      );
      ratingValue = (() {
        final ratingDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/rating',
          violations,
        );
        return ratingDecoded == null
            ? null
            : PatchValue<int>.set(ratingDecoded);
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
    PatchValue<String>? authorValue;
    if (ops != null && ops.containsKey('author')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['author'],
        '$prefix/author',
        violations,
      );
      authorValue = (() {
        final authorDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/author',
          violations,
        );
        return authorDecoded == null
            ? null
            : PatchValue<String>.set(authorDecoded);
      })();
    }
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductReviewPatch>(
        targetType: 'ProductReviewPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductReviewPatch>(
      ProductReviewPatch(
        productKey: productKeyValue ?? const PatchValue<String>.unchanged(),
        reviewId: reviewIdValue ?? const PatchValue<String>.unchanged(),
        rating: ratingValue ?? const PatchValue<int>.unchanged(),
        body: bodyValue ?? const PatchValue<String>.unchanged(),
        author: authorValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ProductReviewMockData {
  ProductReviewMockData._();

  static ProductReview single({
    int seed = 0,
    int depth = 0,
    ProductReviewKey? key,
  }) {
    return ProductReview.fromTrusted(
      productKey: key != null ? key.productKey : 'productkey-${seed}',
      reviewId: key != null ? key.reviewId : 'reviewid-${seed}',
      rating: seed % 97 + 925,
      body: 'body-${seed}',
      author: 'author-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
    );
  }

  static ProductReview? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductReview> list({int count = 10}) {
    return List<ProductReview>.generate(count, (index) => single(seed: index));
  }

  static ProductReviewPatch samplePatch() {
    var patch = ProductReviewPatch();
    patch = patch.withProductKey('productkey-${0}');
    patch = patch.withReviewId('reviewid-${0}');
    patch = patch.withRating(0 % 97 + 925);
    patch = patch.withBody('body-${0}');
    patch = patch.withAuthor('author-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    return patch;
  }
}

class ProductReviewWireFixtures {
  ProductReviewWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductReviewMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('productKey'));
    maps.add(Map<String, Object?>.of(base)..['productKey'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('reviewId'));
    maps.add(Map<String, Object?>.of(base)..['reviewId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('rating'));
    maps.add(Map<String, Object?>.of(base)..['rating'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('body'));
    maps.add(Map<String, Object?>.of(base)..['body'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('author'));
    maps.add(Map<String, Object?>.of(base)..['author'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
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

/// Typed lenses over [ProductReview] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductReview.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductReviewLenses {
  const ProductReviewLenses();

  ZorphyLens<ProductReview, String> get productKey =>
      const ZorphyLens<ProductReview, String>(
        path: ProductReview.productKeyPointer,
        get: _getProductKey,
        set: _setProductKey,
      );

  static String _getProductKey(ProductReview root) => root.productKey;

  static ProductReview _setProductKey(ProductReview root, String value) =>
      root.copyWith(productKey: value);

  ZorphyLens<ProductReview, String> get reviewId =>
      const ZorphyLens<ProductReview, String>(
        path: ProductReview.reviewIdPointer,
        get: _getReviewId,
        set: _setReviewId,
      );

  static String _getReviewId(ProductReview root) => root.reviewId;

  static ProductReview _setReviewId(ProductReview root, String value) =>
      root.copyWith(reviewId: value);

  ZorphyLens<ProductReview, int> get rating =>
      const ZorphyLens<ProductReview, int>(
        path: ProductReview.ratingPointer,
        get: _getRating,
        set: _setRating,
      );

  static int _getRating(ProductReview root) => root.rating;

  static ProductReview _setRating(ProductReview root, int value) =>
      root.copyWith(rating: value);

  ZorphyLens<ProductReview, String> get body =>
      const ZorphyLens<ProductReview, String>(
        path: ProductReview.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static String _getBody(ProductReview root) => root.body;

  static ProductReview _setBody(ProductReview root, String value) =>
      root.copyWith(body: value);

  ZorphyLens<ProductReview, String> get author =>
      const ZorphyLens<ProductReview, String>(
        path: ProductReview.authorPointer,
        get: _getAuthor,
        set: _setAuthor,
      );

  static String _getAuthor(ProductReview root) => root.author;

  static ProductReview _setAuthor(ProductReview root, String value) =>
      root.copyWith(author: value);

  ZorphyLens<ProductReview, DateTime> get createdAt =>
      const ZorphyLens<ProductReview, DateTime>(
        path: ProductReview.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ProductReview root) => root.createdAt;

  static ProductReview _setCreatedAt(ProductReview root, DateTime value) =>
      root.copyWith(createdAt: value);
}

/// Typed field descriptors over [ProductReview] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductReviewFields.all`.
abstract final class ProductReviewFields {
  static const ZorphyField<ProductReview, String> productKey =
      ZorphyField<ProductReview, String>(
        name: 'productKey',
        jsonKey: 'productKey',
        pointer: ProductReview.productKeyPointer,
        get: _getProductKey,
        set: _setProductKey,
      );

  static const ZorphyField<ProductReview, String> reviewId =
      ZorphyField<ProductReview, String>(
        name: 'reviewId',
        jsonKey: 'reviewId',
        pointer: ProductReview.reviewIdPointer,
        get: _getReviewId,
        set: _setReviewId,
      );

  static const ZorphyField<ProductReview, int> rating =
      ZorphyField<ProductReview, int>(
        name: 'rating',
        jsonKey: 'rating',
        pointer: ProductReview.ratingPointer,
        get: _getRating,
        set: _setRating,
      );

  static const ZorphyField<ProductReview, String> body =
      ZorphyField<ProductReview, String>(
        name: 'body',
        jsonKey: 'body',
        pointer: ProductReview.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static const ZorphyField<ProductReview, String> author =
      ZorphyField<ProductReview, String>(
        name: 'author',
        jsonKey: 'author',
        pointer: ProductReview.authorPointer,
        get: _getAuthor,
        set: _setAuthor,
      );

  static const ZorphyField<ProductReview, DateTime> createdAt =
      ZorphyField<ProductReview, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductReview.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static final List<ZorphyField<ProductReview, Object?>> all =
      List.unmodifiable([
        productKey.asObject,
        reviewId.asObject,
        rating.asObject,
        body.asObject,
        author.asObject,
        createdAt.asObject,
      ]);

  static const ProductReviewKeyField key = ProductReviewKeyField();

  static String _getProductKey(ProductReview root) => root.productKey;

  static ProductReview _setProductKey(ProductReview root, String value) =>
      root.copyWith(productKey: value);

  static String _getReviewId(ProductReview root) => root.reviewId;

  static ProductReview _setReviewId(ProductReview root, String value) =>
      root.copyWith(reviewId: value);

  static int _getRating(ProductReview root) => root.rating;

  static ProductReview _setRating(ProductReview root, int value) =>
      root.copyWith(rating: value);

  static String _getBody(ProductReview root) => root.body;

  static ProductReview _setBody(ProductReview root, String value) =>
      root.copyWith(body: value);

  static String _getAuthor(ProductReview root) => root.author;

  static ProductReview _setAuthor(ProductReview root, String value) =>
      root.copyWith(author: value);

  static DateTime _getCreatedAt(ProductReview root) => root.createdAt;

  static ProductReview _setCreatedAt(ProductReview root, DateTime value) =>
      root.copyWith(createdAt: value);
}

/// The composite principal-key field of [ProductReview]
/// (zorphy#997).
final class ProductReviewKeyField {
  const ProductReviewKeyField();

  ZorphyFilter<ProductReview> equals({
    required String productKey,
    required String reviewId,
  }) {
    return ZorphyAnd<ProductReview>(<ZorphyFilter<ProductReview>>[
      ProductReviewFields.productKey.equals(productKey),
      ProductReviewFields.reviewId.equals(reviewId),
    ]);
  }

  ZorphyFilter<ProductReview> isIn(Iterable<ProductReviewKey> keys) {
    return ZorphyOr<ProductReview>([
      for (final key in keys)
        equals(productKey: key.productKey, reviewId: key.reviewId),
    ]);
  }

  ZorphyKeySort<ProductReview> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<ProductReview>(
      components: [
        ProductReviewFields.productKey.asObject,
        ProductReviewFields.reviewId.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<ProductReview> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<ProductReview>(
      components: [
        ProductReviewFields.productKey.asObject,
        ProductReviewFields.reviewId.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [ProductReview] (issue #251).
final class _ProductReviewDescriptor
    implements
        ZorphyCompositeKeyDescriptor<ProductReview, ProductReviewKey>,
        ZorphyPatchWireDecodable<ProductReview>,
        ZorphyKeyMapDigestible<ProductReview>,
        ZorphyCompositeKeyDigestible<ProductReview, ProductReviewKey> {
  const _ProductReviewDescriptor._();

  String get typeName {
    return 'ProductReview';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ProductReview, Object?>> get principalKeyFields {
    return [
      Field<ProductReview, Object?>(
        'productKey',
        (entity) => entity.productKey,
        (entity, value) => entity.copyWith(productKey: value as String),
      ),
      Field<ProductReview, Object?>(
        'reviewId',
        (entity) => entity.reviewId,
        (entity, value) => entity.copyWith(reviewId: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(ProductReview entity) {
    return <String, Object?>{
      'productKey': entity.productKey,
      'reviewId': entity.reviewId,
    };
  }

  ZorphyBoundaryResult<void> validateKey(ProductReview entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProductReview',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProductReview entity) {
    return _keySegment('productKey', entity.productKey) +
        _keySegment('reviewId', entity.reviewId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(ProductReviewKey key) {
    return _keySegment('productKey', key.productKey) +
        _keySegment('reviewId', key.reviewId);
  }

  Object? keyComponent(ProductReview entity, String field) {
    switch (field) {
      case 'productKey':
        return entity.productKey;
      case 'reviewId':
        return entity.reviewId;
    }
    return null;
  }

  ZorphyBoundaryResult<ProductReviewKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['productKey'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ProductReview.productKeyPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['reviewId'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: ProductReview.reviewIdPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProductReview',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((productKey: c0 as String, reviewId: c1 as String));
  }

  List<Field<ProductReview, Object?>> get fields {
    return [
      Field<ProductReview, Object?>(
        'productKey',
        (entity) => entity.productKey,
        (entity, value) => entity.copyWith(productKey: value as String),
      ),
      Field<ProductReview, Object?>(
        'reviewId',
        (entity) => entity.reviewId,
        (entity, value) => entity.copyWith(reviewId: value as String),
      ),
      Field<ProductReview, Object?>(
        'rating',
        (entity) => entity.rating,
        (entity, value) => entity.copyWith(rating: value as int),
      ),
      Field<ProductReview, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value as String),
      ),
      Field<ProductReview, Object?>(
        'author',
        (entity) => entity.author,
        (entity, value) => entity.copyWith(author: value as String),
      ),
      Field<ProductReview, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ProductReview>> get indexes {
    return const <ZorphyIndex<ProductReview>>[];
  }

  ZorphyPatch<ProductReview> diff(ProductReview previous, ProductReview next) {
    return ProductReviewPatch.diff(previous, next);
  }

  ProductReview applyPatch(
    ProductReview entity,
    ZorphyPatch<ProductReview> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProductReview entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductReview> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductReview.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProductReview>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductReviewPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProductReview>>>(
          (value) => BoundaryOk<ZorphyPatch<ProductReview>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProductReview>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(
        _keySegment('productKey', value.productKey) +
            _keySegment('reviewId', value.reviewId),
      ),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Field<ProductReview, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProductReview> a,
    ZorphyPatch<ProductReview> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ProductReview> composePatches(
    ZorphyPatch<ProductReview> base,
    ZorphyPatch<ProductReview> next,
  ) {
    return base.compose(next);
  }
}
