// dart format width=80
part of 'notification_item.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class NotificationItem
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const NotificationItem.fromTrusted({
    required this.notificationId,
    required this.kind,
    required this.targetRef,
    required this.title,
    required this.createdAt,
    this.readAt,
    this.consumedAt,
  });

  final String notificationId;

  final String kind;

  final String targetRef;

  final String title;

  final DateTime createdAt;

  final DateTime? readAt;

  final DateTime? consumedAt;

  static const NotificationItemLenses lenses = NotificationItemLenses();

  static const ZorphySingleKeyDescriptor<NotificationItem> descriptor =
      _NotificationItemDescriptor._();

  static const String notificationIdPointer = '/notificationId';

  static const String kindPointer = '/kind';

  static const String targetRefPointer = '/targetRef';

  static const String titlePointer = '/title';

  static const String createdAtPointer = '/createdAt';

  static const String readAtPointer = '/readAt';

  static const String consumedAtPointer = '/consumedAt';

  NotificationItemCopyWith get copyWith => _NotificationItemCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationItem &&
        this.notificationId == other.notificationId &&
        this.kind == other.kind &&
        this.targetRef == other.targetRef &&
        this.title == other.title &&
        this.createdAt == other.createdAt &&
        this.readAt == other.readAt &&
        this.consumedAt == other.consumedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    notificationId,
    kind,
    targetRef,
    title,
    createdAt,
    readAt,
    consumedAt,
  ]);

  @override
  String toString() =>
      'NotificationItem(notificationId: ${notificationId}, kind: ${kind}, targetRef: ${targetRef}, title: ${title}, createdAt: ${createdAt}, readAt: ${readAt}, consumedAt: ${consumedAt})';

  String get principalKey => notificationId;

  static ZorphyBoundaryResult<NotificationItem> fromWire(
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
      return BoundaryErr<NotificationItem>(
        targetType: 'NotificationItem',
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
          'notificationId',
          'kind',
          'targetRef',
          'title',
          'createdAt',
          'readAt',
          'consumedAt',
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
    final Object? raw_notificationId = rawMap['notificationId'];
    final String? _notificationId = _boundaryAs<String>(
      raw_notificationId,
      notificationIdPointer,
      violations,
    );
    final Object? raw_kind = rawMap['kind'];
    final String? _kind = _boundaryAs<String>(
      raw_kind,
      kindPointer,
      violations,
    );
    final Object? raw_targetRef = rawMap['targetRef'];
    final String? _targetRef = _boundaryAs<String>(
      raw_targetRef,
      targetRefPointer,
      violations,
    );
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_readAt = rawMap['readAt'];
    DateTime? _readAt;
    if (raw_readAt != null) {
      _readAt = _boundaryDateTime(raw_readAt, readAtPointer, violations);
    }
    final Object? raw_consumedAt = rawMap['consumedAt'];
    DateTime? _consumedAt;
    if (raw_consumedAt != null) {
      _consumedAt = _boundaryDateTime(
        raw_consumedAt,
        consumedAtPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<NotificationItem>(
        targetType: 'NotificationItem',
        violations: violations,
      );
    }
    return BoundaryOk<NotificationItem>(
      NotificationItem.fromTrusted(
        notificationId: _notificationId!,
        kind: _kind!,
        targetRef: _targetRef!,
        title: _title!,
        createdAt: _createdAt!,
        readAt: _readAt,
        consumedAt: _consumedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NotificationItem',
      );
    }
    final map = <String, Object?>{};
    map['notificationId'] = this.notificationId;
    map['kind'] = this.kind;
    map['targetRef'] = this.targetRef;
    map['title'] = this.title;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _readAt = this.readAt;
    if (_readAt != null) {
      map['readAt'] = _readAt.toIso8601String();
    }
    final _consumedAt = this.consumedAt;
    if (_consumedAt != null) {
      map['consumedAt'] = _consumedAt.toIso8601String();
    }
    return map;
  }

  static ZorphyBoundaryResult<NotificationItem> fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationItem.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NotificationItem].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NotificationItem, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      notificationIdPointer => ZorphyLens<NotificationItem, Object?>(
        path: notificationIdPointer,
        get: (root) => root.notificationId,
        set: (root, value) => root.copyWith(notificationId: value as String),
      ),
      kindPointer => ZorphyLens<NotificationItem, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) => root.copyWith(kind: value as String),
      ),
      targetRefPointer => ZorphyLens<NotificationItem, Object?>(
        path: targetRefPointer,
        get: (root) => root.targetRef,
        set: (root, value) => root.copyWith(targetRef: value as String),
      ),
      titlePointer => ZorphyLens<NotificationItem, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      createdAtPointer => ZorphyLens<NotificationItem, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      readAtPointer => ZorphyLens<NotificationItem, Object?>(
        path: readAtPointer,
        get: (root) => root.readAt,
        set: (root, value) => root.copyWith(readAt: value as DateTime?),
      ),
      consumedAtPointer => ZorphyLens<NotificationItem, Object?>(
        path: consumedAtPointer,
        get: (root) => root.consumedAt,
        set: (root, value) => root.copyWith(consumedAt: value as DateTime?),
      ),
      _ => null,
    };
  }
}

abstract interface class NotificationItemCopyWith {
  NotificationItem call({
    String? notificationId,
    String? kind,
    String? targetRef,
    String? title,
    DateTime? createdAt,
    Object? readAt = _sentinel,
    Object? consumedAt = _sentinel,
  });
}

final class _NotificationItemCopyWith implements NotificationItemCopyWith {
  const _NotificationItemCopyWith(this._value);

  final NotificationItem _value;

  @override
  NotificationItem call({
    Object? notificationId,
    Object? kind,
    Object? targetRef,
    Object? title,
    Object? createdAt,
    Object? readAt = _sentinel,
    Object? consumedAt = _sentinel,
  }) {
    _value;
    return NotificationItem.fromTrusted(
      notificationId: notificationId == null
          ? _value.notificationId
          : notificationId as String,
      kind: kind == null ? _value.kind : kind as String,
      targetRef: targetRef == null ? _value.targetRef : targetRef as String,
      title: title == null ? _value.title : title as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      readAt: _zorphyCopyWithIdentical(readAt, _sentinel)
          ? _value.readAt
          : readAt as DateTime?,
      consumedAt: _zorphyCopyWithIdentical(consumedAt, _sentinel)
          ? _value.consumedAt
          : consumedAt as DateTime?,
    );
  }
}

final class NotificationItemPatch implements ZorphyPatch<NotificationItem> {
  NotificationItemPatch({
    PatchValue<String> notificationId = const PatchValue.unchanged(),
    PatchValue<String> kind = const PatchValue.unchanged(),
    PatchValue<String> targetRef = const PatchValue.unchanged(),
    PatchValue<String> title = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<DateTime?> readAt = const PatchValue.unchanged(),
    PatchValue<DateTime?> consumedAt = const PatchValue.unchanged(),
  }) : notificationId = notificationId,
       kind = kind,
       targetRef = targetRef,
       title = title,
       createdAt = createdAt,
       readAt = readAt,
       consumedAt = consumedAt;

  final PatchValue<String> notificationId;

  final PatchValue<String> kind;

  final PatchValue<String> targetRef;

  final PatchValue<String> title;

  final PatchValue<DateTime> createdAt;

  final PatchValue<DateTime?> readAt;

  final PatchValue<DateTime?> consumedAt;

  NotificationItemPatch withNotificationId(String value) {
    return NotificationItemPatch(
      notificationId: PatchValue.set(value),
      kind: this.kind,
      targetRef: this.targetRef,
      title: this.title,
      createdAt: this.createdAt,
      readAt: this.readAt,
      consumedAt: this.consumedAt,
    );
  }

  NotificationItemPatch withKind(String value) {
    return NotificationItemPatch(
      notificationId: this.notificationId,
      kind: PatchValue.set(value),
      targetRef: this.targetRef,
      title: this.title,
      createdAt: this.createdAt,
      readAt: this.readAt,
      consumedAt: this.consumedAt,
    );
  }

  NotificationItemPatch withTargetRef(String value) {
    return NotificationItemPatch(
      notificationId: this.notificationId,
      kind: this.kind,
      targetRef: PatchValue.set(value),
      title: this.title,
      createdAt: this.createdAt,
      readAt: this.readAt,
      consumedAt: this.consumedAt,
    );
  }

  NotificationItemPatch withTitle(String value) {
    return NotificationItemPatch(
      notificationId: this.notificationId,
      kind: this.kind,
      targetRef: this.targetRef,
      title: PatchValue.set(value),
      createdAt: this.createdAt,
      readAt: this.readAt,
      consumedAt: this.consumedAt,
    );
  }

  NotificationItemPatch withCreatedAt(DateTime value) {
    return NotificationItemPatch(
      notificationId: this.notificationId,
      kind: this.kind,
      targetRef: this.targetRef,
      title: this.title,
      createdAt: PatchValue.set(value),
      readAt: this.readAt,
      consumedAt: this.consumedAt,
    );
  }

  NotificationItemPatch withReadAt(DateTime? value) {
    return NotificationItemPatch(
      notificationId: this.notificationId,
      kind: this.kind,
      targetRef: this.targetRef,
      title: this.title,
      createdAt: this.createdAt,
      readAt: PatchValue.set(value),
      consumedAt: this.consumedAt,
    );
  }

  NotificationItemPatch withConsumedAt(DateTime? value) {
    return NotificationItemPatch(
      notificationId: this.notificationId,
      kind: this.kind,
      targetRef: this.targetRef,
      title: this.title,
      createdAt: this.createdAt,
      readAt: this.readAt,
      consumedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return notificationId.isUnchanged &&
        kind.isUnchanged &&
        targetRef.isUnchanged &&
        title.isUnchanged &&
        createdAt.isUnchanged &&
        readAt.isUnchanged &&
        consumedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.notificationId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? NotificationItem.notificationIdPointer
            : '${NotificationItem.notificationIdPointer}$pointer',
      );
    }
    for (final pointer in this.kind.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? NotificationItem.kindPointer
            : '${NotificationItem.kindPointer}$pointer',
      );
    }
    for (final pointer in this.targetRef.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? NotificationItem.targetRefPointer
            : '${NotificationItem.targetRefPointer}$pointer',
      );
    }
    for (final pointer in this.title.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? NotificationItem.titlePointer
            : '${NotificationItem.titlePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? NotificationItem.createdAtPointer
            : '${NotificationItem.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.readAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? NotificationItem.readAtPointer
            : '${NotificationItem.readAtPointer}$pointer',
      );
    }
    for (final pointer in this.consumedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? NotificationItem.consumedAtPointer
            : '${NotificationItem.consumedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  NotificationItem apply(covariant NotificationItem target) {
    if (isEmpty) return target;
    return target.copyWith(
      notificationId: this.notificationId.isUnchanged
          ? target.notificationId
          : this.notificationId.valueOrNull,
      kind: this.kind.isUnchanged ? target.kind : this.kind.valueOrNull,
      targetRef: this.targetRef.isUnchanged
          ? target.targetRef
          : this.targetRef.valueOrNull,
      title: this.title.isUnchanged ? target.title : this.title.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      readAt: this.readAt.isUnchanged ? target.readAt : this.readAt.valueOrNull,
      consumedAt: this.consumedAt.isUnchanged
          ? target.consumedAt
          : this.consumedAt.valueOrNull,
    );
  }

  @override
  NotificationItemPatch compose(ZorphyPatch<NotificationItem> next) {
    if (next.isEmpty) return this;
    if (next is! NotificationItemPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'NotificationItemPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return NotificationItemPatch(
      notificationId: next.notificationId.isUnchanged
          ? this.notificationId
          : next.notificationId,
      kind: next.kind.isUnchanged ? this.kind : next.kind,
      targetRef: next.targetRef.isUnchanged ? this.targetRef : next.targetRef,
      title: next.title.isUnchanged ? this.title : next.title,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      readAt: next.readAt.isUnchanged ? this.readAt : next.readAt,
      consumedAt: next.consumedAt.isUnchanged
          ? this.consumedAt
          : next.consumedAt,
    );
  }

  @override
  NotificationItemPatch invert(NotificationItem before) {
    return NotificationItemPatch(
      notificationId: this.notificationId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.notificationId),
      kind: this.kind.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.kind),
      targetRef: this.targetRef.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.targetRef),
      title: this.title.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.title),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      readAt: this.readAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.readAt),
      consumedAt: this.consumedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.consumedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.notificationId.isSet)
      wire['notificationId'] = this.notificationId.valueOrNull;
    if (this.kind.isSet) wire['kind'] = this.kind.valueOrNull;
    if (this.targetRef.isSet) wire['targetRef'] = this.targetRef.valueOrNull;
    if (this.title.isSet) wire['title'] = this.title.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.readAt.isSet)
      wire['readAt'] = this.readAt.valueOrNull?.toIso8601String();
    if (this.consumedAt.isSet)
      wire['consumedAt'] = this.consumedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'NotificationItem',
      'patchKind': 'NotificationItem',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static NotificationItemPatch diff(
    NotificationItem previous,
    NotificationItem next,
  ) {
    if (identical(previous, next)) return NotificationItemPatch();
    final patch_notificationId = previous.notificationId != next.notificationId
        ? PatchValue<String>.set(next.notificationId)
        : const PatchValue<String>.unchanged();
    final patch_kind = previous.kind != next.kind
        ? PatchValue<String>.set(next.kind)
        : const PatchValue<String>.unchanged();
    final patch_targetRef = previous.targetRef != next.targetRef
        ? PatchValue<String>.set(next.targetRef)
        : const PatchValue<String>.unchanged();
    final patch_title = previous.title != next.title
        ? PatchValue<String>.set(next.title)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_readAt = previous.readAt != next.readAt
        ? PatchValue<DateTime?>.set(next.readAt)
        : const PatchValue<DateTime?>.unchanged();
    final patch_consumedAt = previous.consumedAt != next.consumedAt
        ? PatchValue<DateTime?>.set(next.consumedAt)
        : const PatchValue<DateTime?>.unchanged();
    return NotificationItemPatch(
      notificationId: patch_notificationId,
      kind: patch_kind,
      targetRef: patch_targetRef,
      title: patch_title,
      createdAt: patch_createdAt,
      readAt: patch_readAt,
      consumedAt: patch_consumedAt,
    );
  }

  static ZorphyBoundaryResult<NotificationItemPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? notificationIdValue;
    if (ops != null && ops.containsKey('notificationId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['notificationId'],
        '$prefix/notificationId',
        violations,
      );
      notificationIdValue = (() {
        final notificationIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/notificationId',
          violations,
        );
        return notificationIdDecoded == null
            ? null
            : PatchValue<String>.set(notificationIdDecoded);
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
    PatchValue<String>? targetRefValue;
    if (ops != null && ops.containsKey('targetRef')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['targetRef'],
        '$prefix/targetRef',
        violations,
      );
      targetRefValue = (() {
        final targetRefDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/targetRef',
          violations,
        );
        return targetRefDecoded == null
            ? null
            : PatchValue<String>.set(targetRefDecoded);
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
    PatchValue<DateTime?>? readAtValue;
    if (ops != null && ops.containsKey('readAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['readAt'],
        '$prefix/readAt',
        violations,
      );
      readAtValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final readAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/readAt',
          violations,
        );
        return readAtDecoded == null
            ? null
            : PatchValue<DateTime?>.set(readAtDecoded);
      })();
    }
    PatchValue<DateTime?>? consumedAtValue;
    if (ops != null && ops.containsKey('consumedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['consumedAt'],
        '$prefix/consumedAt',
        violations,
      );
      consumedAtValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final consumedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/consumedAt',
          violations,
        );
        return consumedAtDecoded == null
            ? null
            : PatchValue<DateTime?>.set(consumedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<NotificationItemPatch>(
        targetType: 'NotificationItemPatch',
        violations: violations,
      );
    }
    return BoundaryOk<NotificationItemPatch>(
      NotificationItemPatch(
        notificationId:
            notificationIdValue ?? const PatchValue<String>.unchanged(),
        kind: kindValue ?? const PatchValue<String>.unchanged(),
        targetRef: targetRefValue ?? const PatchValue<String>.unchanged(),
        title: titleValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        readAt: readAtValue ?? const PatchValue<DateTime?>.unchanged(),
        consumedAt: consumedAtValue ?? const PatchValue<DateTime?>.unchanged(),
      ),
    );
  }
}

class NotificationItemMockData {
  NotificationItemMockData._();

  static NotificationItem single({int seed = 0, int depth = 0}) {
    return NotificationItem.fromTrusted(
      notificationId: 'notificationid-${seed}',
      kind: 'kind-${seed}',
      targetRef: 'targetref-${seed}',
      title: 'title-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      readAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 793)),
      consumedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 483)),
    );
  }

  static NotificationItem? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NotificationItem> list({int count = 10}) {
    return List<NotificationItem>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static NotificationItemPatch samplePatch() {
    var patch = NotificationItemPatch();
    patch = patch.withNotificationId('notificationid-${0}');
    patch = patch.withKind('kind-${0}');
    patch = patch.withTargetRef('targetref-${0}');
    patch = patch.withTitle('title-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withReadAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 793)),
    );
    patch = patch.withConsumedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 483)),
    );
    return patch;
  }
}

class NotificationItemWireFixtures {
  NotificationItemWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NotificationItemMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('notificationId'));
    maps.add(Map<String, Object?>.of(base)..['notificationId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('kind'));
    maps.add(Map<String, Object?>.of(base)..['kind'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('targetRef'));
    maps.add(Map<String, Object?>.of(base)..['targetRef'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('title'));
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['readAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['consumedAt'] = 'not-a-datetime');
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

/// Typed lenses over [NotificationItem] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NotificationItem.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NotificationItemLenses {
  const NotificationItemLenses();

  ZorphyLens<NotificationItem, String> get notificationId =>
      const ZorphyLens<NotificationItem, String>(
        path: NotificationItem.notificationIdPointer,
        get: _getNotificationId,
        set: _setNotificationId,
      );

  static String _getNotificationId(NotificationItem root) =>
      root.notificationId;

  static NotificationItem _setNotificationId(
    NotificationItem root,
    String value,
  ) => root.copyWith(notificationId: value);

  ZorphyLens<NotificationItem, String> get kind =>
      const ZorphyLens<NotificationItem, String>(
        path: NotificationItem.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static String _getKind(NotificationItem root) => root.kind;

  static NotificationItem _setKind(NotificationItem root, String value) =>
      root.copyWith(kind: value);

  ZorphyLens<NotificationItem, String> get targetRef =>
      const ZorphyLens<NotificationItem, String>(
        path: NotificationItem.targetRefPointer,
        get: _getTargetRef,
        set: _setTargetRef,
      );

  static String _getTargetRef(NotificationItem root) => root.targetRef;

  static NotificationItem _setTargetRef(NotificationItem root, String value) =>
      root.copyWith(targetRef: value);

  ZorphyLens<NotificationItem, String> get title =>
      const ZorphyLens<NotificationItem, String>(
        path: NotificationItem.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(NotificationItem root) => root.title;

  static NotificationItem _setTitle(NotificationItem root, String value) =>
      root.copyWith(title: value);

  ZorphyLens<NotificationItem, DateTime> get createdAt =>
      const ZorphyLens<NotificationItem, DateTime>(
        path: NotificationItem.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(NotificationItem root) => root.createdAt;

  static NotificationItem _setCreatedAt(
    NotificationItem root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<NotificationItem, DateTime?> get readAt =>
      const ZorphyLens<NotificationItem, DateTime?>(
        path: NotificationItem.readAtPointer,
        get: _getReadAt,
        set: _setReadAt,
      );

  static DateTime? _getReadAt(NotificationItem root) => root.readAt;

  static NotificationItem _setReadAt(NotificationItem root, DateTime? value) =>
      root.copyWith(readAt: value);

  ZorphyLens<NotificationItem, DateTime?> get consumedAt =>
      const ZorphyLens<NotificationItem, DateTime?>(
        path: NotificationItem.consumedAtPointer,
        get: _getConsumedAt,
        set: _setConsumedAt,
      );

  static DateTime? _getConsumedAt(NotificationItem root) => root.consumedAt;

  static NotificationItem _setConsumedAt(
    NotificationItem root,
    DateTime? value,
  ) => root.copyWith(consumedAt: value);
}

/// Typed field descriptors over [NotificationItem] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NotificationItemFields.all`.
abstract final class NotificationItemFields {
  static const ZorphyField<NotificationItem, String> notificationId =
      ZorphyField<NotificationItem, String>(
        name: 'notificationId',
        jsonKey: 'notificationId',
        pointer: NotificationItem.notificationIdPointer,
        get: _getNotificationId,
        set: _setNotificationId,
      );

  static const ZorphyField<NotificationItem, String> kind =
      ZorphyField<NotificationItem, String>(
        name: 'kind',
        jsonKey: 'kind',
        pointer: NotificationItem.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static const ZorphyField<NotificationItem, String> targetRef =
      ZorphyField<NotificationItem, String>(
        name: 'targetRef',
        jsonKey: 'targetRef',
        pointer: NotificationItem.targetRefPointer,
        get: _getTargetRef,
        set: _setTargetRef,
      );

  static const ZorphyField<NotificationItem, String> title =
      ZorphyField<NotificationItem, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: NotificationItem.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<NotificationItem, DateTime> createdAt =
      ZorphyField<NotificationItem, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: NotificationItem.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<NotificationItem, DateTime?> readAt =
      ZorphyField<NotificationItem, DateTime?>(
        name: 'readAt',
        jsonKey: 'readAt',
        pointer: NotificationItem.readAtPointer,
        get: _getReadAt,
        set: _setReadAt,
      );

  static const ZorphyField<NotificationItem, DateTime?> consumedAt =
      ZorphyField<NotificationItem, DateTime?>(
        name: 'consumedAt',
        jsonKey: 'consumedAt',
        pointer: NotificationItem.consumedAtPointer,
        get: _getConsumedAt,
        set: _setConsumedAt,
      );

  static final List<ZorphyField<NotificationItem, Object?>> all =
      List.unmodifiable([
        notificationId.asObject,
        kind.asObject,
        targetRef.asObject,
        title.asObject,
        createdAt.asObject,
        readAt.asObject,
        consumedAt.asObject,
      ]);

  static String _getNotificationId(NotificationItem root) =>
      root.notificationId;

  static NotificationItem _setNotificationId(
    NotificationItem root,
    String value,
  ) => root.copyWith(notificationId: value);

  static String _getKind(NotificationItem root) => root.kind;

  static NotificationItem _setKind(NotificationItem root, String value) =>
      root.copyWith(kind: value);

  static String _getTargetRef(NotificationItem root) => root.targetRef;

  static NotificationItem _setTargetRef(NotificationItem root, String value) =>
      root.copyWith(targetRef: value);

  static String _getTitle(NotificationItem root) => root.title;

  static NotificationItem _setTitle(NotificationItem root, String value) =>
      root.copyWith(title: value);

  static DateTime _getCreatedAt(NotificationItem root) => root.createdAt;

  static NotificationItem _setCreatedAt(
    NotificationItem root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime? _getReadAt(NotificationItem root) => root.readAt;

  static NotificationItem _setReadAt(NotificationItem root, DateTime? value) =>
      root.copyWith(readAt: value);

  static DateTime? _getConsumedAt(NotificationItem root) => root.consumedAt;

  static NotificationItem _setConsumedAt(
    NotificationItem root,
    DateTime? value,
  ) => root.copyWith(consumedAt: value);
}

/// The reflection-free descriptor for [NotificationItem] (issue #251).
final class _NotificationItemDescriptor
    implements
        ZorphySingleKeyDescriptor<NotificationItem>,
        ZorphyPatchWireDecodable<NotificationItem>,
        ZorphyKeyMapDigestible<NotificationItem>,
        ZorphySingleKeyDigestible<NotificationItem> {
  const _NotificationItemDescriptor._();

  String get typeName {
    return 'NotificationItem';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<NotificationItem, Object?>> get principalKeyFields {
    return [
      Field<NotificationItem, Object?>(
        'notificationId',
        (entity) => entity.notificationId,
        (entity, value) => entity.copyWith(notificationId: value as String),
      ),
    ];
  }

  Field<NotificationItem, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(NotificationItem entity) {
    return <String, Object?>{'notificationId': entity.notificationId};
  }

  ZorphyBoundaryResult<void> validateKey(NotificationItem entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'NotificationItem',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(NotificationItem entity) {
    return _keySegment('notificationId', entity.notificationId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'notificationId', 'expected String');
    }
    return _keySegment('notificationId', key);
  }

  Object? keyComponent(NotificationItem entity, String field) {
    switch (field) {
      case 'notificationId':
        return entity.notificationId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['notificationId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: NotificationItem.notificationIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'NotificationItem',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<NotificationItem, Object?>> get fields {
    return [
      Field<NotificationItem, Object?>(
        'notificationId',
        (entity) => entity.notificationId,
        (entity, value) => entity.copyWith(notificationId: value as String),
      ),
      Field<NotificationItem, Object?>(
        'kind',
        (entity) => entity.kind,
        (entity, value) => entity.copyWith(kind: value as String),
      ),
      Field<NotificationItem, Object?>(
        'targetRef',
        (entity) => entity.targetRef,
        (entity, value) => entity.copyWith(targetRef: value as String),
      ),
      Field<NotificationItem, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String),
      ),
      Field<NotificationItem, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<NotificationItem, Object?>(
        'readAt',
        (entity) => entity.readAt,
        (entity, value) => entity.copyWith(readAt: value as DateTime?),
      ),
      Field<NotificationItem, Object?>(
        'consumedAt',
        (entity) => entity.consumedAt,
        (entity, value) => entity.copyWith(consumedAt: value as DateTime?),
      ),
    ];
  }

  List<ZorphyIndex<NotificationItem>> get indexes {
    return const <ZorphyIndex<NotificationItem>>[];
  }

  ZorphyPatch<NotificationItem> diff(
    NotificationItem previous,
    NotificationItem next,
  ) {
    return NotificationItemPatch.diff(previous, next);
  }

  NotificationItem applyPatch(
    NotificationItem entity,
    ZorphyPatch<NotificationItem> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(NotificationItem entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NotificationItem> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NotificationItem.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<NotificationItem>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return NotificationItemPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<NotificationItem>>>(
          (value) => BoundaryOk<ZorphyPatch<NotificationItem>>(value),
          (error) => BoundaryErr<ZorphyPatch<NotificationItem>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('notificationId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(NotificationItem entity) {
    return entity.notificationId;
  }

  Field<NotificationItem, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<NotificationItem> a,
    ZorphyPatch<NotificationItem> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<NotificationItem> composePatches(
    ZorphyPatch<NotificationItem> base,
    ZorphyPatch<NotificationItem> next,
  ) {
    return base.compose(next);
  }
}
