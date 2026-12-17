// dart format width=80
part of 'support_message.dart';

// ignore_for_file: type=lint
typedef SupportMessageKey = ({String threadId, String messageId});

final class SupportMessage
    implements ZorphyEntityBase<SupportMessageKey>, ZorphyBoundedWireEncodable {
  const SupportMessage.fromTrusted({
    required this.threadId,
    required this.messageId,
    required this.sender,
    required this.body,
    required this.sentAt,
  });

  final String threadId;

  final String messageId;

  final String sender;

  final String body;

  final DateTime sentAt;

  static const SupportMessageLenses lenses = SupportMessageLenses();

  static const ZorphyCompositeKeyDescriptor<SupportMessage, SupportMessageKey>
  descriptor = _SupportMessageDescriptor._();

  static const String threadIdPointer = '/threadId';

  static const String messageIdPointer = '/messageId';

  static const String senderPointer = '/sender';

  static const String bodyPointer = '/body';

  static const String sentAtPointer = '/sentAt';

  SupportMessageCopyWith get copyWith => _SupportMessageCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportMessage &&
        this.threadId == other.threadId &&
        this.messageId == other.messageId &&
        this.sender == other.sender &&
        this.body == other.body &&
        this.sentAt == other.sentAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([threadId, messageId, sender, body, sentAt]);

  @override
  String toString() =>
      'SupportMessage(threadId: ${threadId}, messageId: ${messageId}, sender: ${sender}, body: ${body}, sentAt: ${sentAt})';

  SupportMessageKey get principalKey =>
      (threadId: threadId, messageId: messageId);

  static ZorphyBoundaryResult<SupportMessage> fromWire(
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
      return BoundaryErr<SupportMessage>(
        targetType: 'SupportMessage',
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
          'threadId',
          'messageId',
          'sender',
          'body',
          'sentAt',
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
    final Object? raw_threadId = rawMap['threadId'];
    final String? _threadId = _boundaryAs<String>(
      raw_threadId,
      threadIdPointer,
      violations,
    );
    final Object? raw_messageId = rawMap['messageId'];
    final String? _messageId = _boundaryAs<String>(
      raw_messageId,
      messageIdPointer,
      violations,
    );
    final Object? raw_sender = rawMap['sender'];
    final String? _sender = _boundaryAs<String>(
      raw_sender,
      senderPointer,
      violations,
    );
    final Object? raw_body = rawMap['body'];
    final String? _body = _boundaryAs<String>(
      raw_body,
      bodyPointer,
      violations,
    );
    final Object? raw_sentAt = rawMap['sentAt'];
    final DateTime? _sentAt = _boundaryDateTime(
      raw_sentAt,
      sentAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SupportMessage>(
        targetType: 'SupportMessage',
        violations: violations,
      );
    }
    return BoundaryOk<SupportMessage>(
      SupportMessage.fromTrusted(
        threadId: _threadId!,
        messageId: _messageId!,
        sender: _sender!,
        body: _body!,
        sentAt: _sentAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SupportMessage',
      );
    }
    final map = <String, Object?>{};
    map['threadId'] = this.threadId;
    map['messageId'] = this.messageId;
    map['sender'] = this.sender;
    map['body'] = this.body;
    map['sentAt'] = this.sentAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<SupportMessage> fromJson(
    Map<String, dynamic> json,
  ) {
    return SupportMessage.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SupportMessage].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SupportMessage, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      threadIdPointer => ZorphyLens<SupportMessage, Object?>(
        path: threadIdPointer,
        get: (root) => root.threadId,
        set: (root, value) => root.copyWith(threadId: value as String),
      ),
      messageIdPointer => ZorphyLens<SupportMessage, Object?>(
        path: messageIdPointer,
        get: (root) => root.messageId,
        set: (root, value) => root.copyWith(messageId: value as String),
      ),
      senderPointer => ZorphyLens<SupportMessage, Object?>(
        path: senderPointer,
        get: (root) => root.sender,
        set: (root, value) => root.copyWith(sender: value as String),
      ),
      bodyPointer => ZorphyLens<SupportMessage, Object?>(
        path: bodyPointer,
        get: (root) => root.body,
        set: (root, value) => root.copyWith(body: value as String),
      ),
      sentAtPointer => ZorphyLens<SupportMessage, Object?>(
        path: sentAtPointer,
        get: (root) => root.sentAt,
        set: (root, value) => root.copyWith(sentAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class SupportMessageCopyWith {
  SupportMessage call({
    String? threadId,
    String? messageId,
    String? sender,
    String? body,
    DateTime? sentAt,
  });
}

final class _SupportMessageCopyWith implements SupportMessageCopyWith {
  const _SupportMessageCopyWith(this._value);

  final SupportMessage _value;

  @override
  SupportMessage call({
    Object? threadId,
    Object? messageId,
    Object? sender,
    Object? body,
    Object? sentAt,
  }) {
    _value;
    return SupportMessage.fromTrusted(
      threadId: threadId == null ? _value.threadId : threadId as String,
      messageId: messageId == null ? _value.messageId : messageId as String,
      sender: sender == null ? _value.sender : sender as String,
      body: body == null ? _value.body : body as String,
      sentAt: sentAt == null ? _value.sentAt : sentAt as DateTime,
    );
  }
}

final class SupportMessagePatch implements ZorphyPatch<SupportMessage> {
  SupportMessagePatch({
    PatchValue<String> threadId = const PatchValue.unchanged(),
    PatchValue<String> messageId = const PatchValue.unchanged(),
    PatchValue<String> sender = const PatchValue.unchanged(),
    PatchValue<String> body = const PatchValue.unchanged(),
    PatchValue<DateTime> sentAt = const PatchValue.unchanged(),
  }) : threadId = threadId,
       messageId = messageId,
       sender = sender,
       body = body,
       sentAt = sentAt;

  final PatchValue<String> threadId;

  final PatchValue<String> messageId;

  final PatchValue<String> sender;

  final PatchValue<String> body;

  final PatchValue<DateTime> sentAt;

  SupportMessagePatch withThreadId(String value) {
    return SupportMessagePatch(
      threadId: PatchValue.set(value),
      messageId: this.messageId,
      sender: this.sender,
      body: this.body,
      sentAt: this.sentAt,
    );
  }

  SupportMessagePatch withMessageId(String value) {
    return SupportMessagePatch(
      threadId: this.threadId,
      messageId: PatchValue.set(value),
      sender: this.sender,
      body: this.body,
      sentAt: this.sentAt,
    );
  }

  SupportMessagePatch withSender(String value) {
    return SupportMessagePatch(
      threadId: this.threadId,
      messageId: this.messageId,
      sender: PatchValue.set(value),
      body: this.body,
      sentAt: this.sentAt,
    );
  }

  SupportMessagePatch withBody(String value) {
    return SupportMessagePatch(
      threadId: this.threadId,
      messageId: this.messageId,
      sender: this.sender,
      body: PatchValue.set(value),
      sentAt: this.sentAt,
    );
  }

  SupportMessagePatch withSentAt(DateTime value) {
    return SupportMessagePatch(
      threadId: this.threadId,
      messageId: this.messageId,
      sender: this.sender,
      body: this.body,
      sentAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return threadId.isUnchanged &&
        messageId.isUnchanged &&
        sender.isUnchanged &&
        body.isUnchanged &&
        sentAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.threadId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupportMessage.threadIdPointer
            : '${SupportMessage.threadIdPointer}$pointer',
      );
    }
    for (final pointer in this.messageId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupportMessage.messageIdPointer
            : '${SupportMessage.messageIdPointer}$pointer',
      );
    }
    for (final pointer in this.sender.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupportMessage.senderPointer
            : '${SupportMessage.senderPointer}$pointer',
      );
    }
    for (final pointer in this.body.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupportMessage.bodyPointer
            : '${SupportMessage.bodyPointer}$pointer',
      );
    }
    for (final pointer in this.sentAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SupportMessage.sentAtPointer
            : '${SupportMessage.sentAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  SupportMessage apply(covariant SupportMessage target) {
    if (isEmpty) return target;
    return target.copyWith(
      threadId: this.threadId.isUnchanged
          ? target.threadId
          : this.threadId.valueOrNull,
      messageId: this.messageId.isUnchanged
          ? target.messageId
          : this.messageId.valueOrNull,
      sender: this.sender.isUnchanged ? target.sender : this.sender.valueOrNull,
      body: this.body.isUnchanged ? target.body : this.body.valueOrNull,
      sentAt: this.sentAt.isUnchanged ? target.sentAt : this.sentAt.valueOrNull,
    );
  }

  @override
  SupportMessagePatch compose(ZorphyPatch<SupportMessage> next) {
    if (next.isEmpty) return this;
    if (next is! SupportMessagePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'SupportMessagePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return SupportMessagePatch(
      threadId: next.threadId.isUnchanged ? this.threadId : next.threadId,
      messageId: next.messageId.isUnchanged ? this.messageId : next.messageId,
      sender: next.sender.isUnchanged ? this.sender : next.sender,
      body: next.body.isUnchanged ? this.body : next.body,
      sentAt: next.sentAt.isUnchanged ? this.sentAt : next.sentAt,
    );
  }

  @override
  SupportMessagePatch invert(SupportMessage before) {
    return SupportMessagePatch(
      threadId: this.threadId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.threadId),
      messageId: this.messageId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.messageId),
      sender: this.sender.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sender),
      body: this.body.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.body),
      sentAt: this.sentAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sentAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.threadId.isSet) wire['threadId'] = this.threadId.valueOrNull;
    if (this.messageId.isSet) wire['messageId'] = this.messageId.valueOrNull;
    if (this.sender.isSet) wire['sender'] = this.sender.valueOrNull;
    if (this.body.isSet) wire['body'] = this.body.valueOrNull;
    if (this.sentAt.isSet)
      wire['sentAt'] = this.sentAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'SupportMessage',
      'patchKind': 'SupportMessage',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static SupportMessagePatch diff(
    SupportMessage previous,
    SupportMessage next,
  ) {
    if (identical(previous, next)) return SupportMessagePatch();
    final patch_threadId = previous.threadId != next.threadId
        ? PatchValue<String>.set(next.threadId)
        : const PatchValue<String>.unchanged();
    final patch_messageId = previous.messageId != next.messageId
        ? PatchValue<String>.set(next.messageId)
        : const PatchValue<String>.unchanged();
    final patch_sender = previous.sender != next.sender
        ? PatchValue<String>.set(next.sender)
        : const PatchValue<String>.unchanged();
    final patch_body = previous.body != next.body
        ? PatchValue<String>.set(next.body)
        : const PatchValue<String>.unchanged();
    final patch_sentAt = previous.sentAt != next.sentAt
        ? PatchValue<DateTime>.set(next.sentAt)
        : const PatchValue<DateTime>.unchanged();
    return SupportMessagePatch(
      threadId: patch_threadId,
      messageId: patch_messageId,
      sender: patch_sender,
      body: patch_body,
      sentAt: patch_sentAt,
    );
  }

  static ZorphyBoundaryResult<SupportMessagePatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? threadIdValue;
    if (ops != null && ops.containsKey('threadId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['threadId'],
        '$prefix/threadId',
        violations,
      );
      threadIdValue = (() {
        final threadIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/threadId',
          violations,
        );
        return threadIdDecoded == null
            ? null
            : PatchValue<String>.set(threadIdDecoded);
      })();
    }
    PatchValue<String>? messageIdValue;
    if (ops != null && ops.containsKey('messageId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['messageId'],
        '$prefix/messageId',
        violations,
      );
      messageIdValue = (() {
        final messageIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/messageId',
          violations,
        );
        return messageIdDecoded == null
            ? null
            : PatchValue<String>.set(messageIdDecoded);
      })();
    }
    PatchValue<String>? senderValue;
    if (ops != null && ops.containsKey('sender')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sender'],
        '$prefix/sender',
        violations,
      );
      senderValue = (() {
        final senderDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sender',
          violations,
        );
        return senderDecoded == null
            ? null
            : PatchValue<String>.set(senderDecoded);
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
    PatchValue<DateTime>? sentAtValue;
    if (ops != null && ops.containsKey('sentAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sentAt'],
        '$prefix/sentAt',
        violations,
      );
      sentAtValue = (() {
        final sentAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/sentAt',
          violations,
        );
        return sentAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(sentAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SupportMessagePatch>(
        targetType: 'SupportMessagePatch',
        violations: violations,
      );
    }
    return BoundaryOk<SupportMessagePatch>(
      SupportMessagePatch(
        threadId: threadIdValue ?? const PatchValue<String>.unchanged(),
        messageId: messageIdValue ?? const PatchValue<String>.unchanged(),
        sender: senderValue ?? const PatchValue<String>.unchanged(),
        body: bodyValue ?? const PatchValue<String>.unchanged(),
        sentAt: sentAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class SupportMessageMockData {
  SupportMessageMockData._();

  static SupportMessage single({
    int seed = 0,
    int depth = 0,
    SupportMessageKey? key,
  }) {
    return SupportMessage.fromTrusted(
      threadId: key != null ? key.threadId : 'threadid-${seed}',
      messageId: key != null ? key.messageId : 'messageid-${seed}',
      sender: 'sender-${seed}',
      body: 'body-${seed}',
      sentAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 603)),
    );
  }

  static SupportMessage? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SupportMessage> list({int count = 10}) {
    return List<SupportMessage>.generate(count, (index) => single(seed: index));
  }

  static SupportMessagePatch samplePatch() {
    var patch = SupportMessagePatch();
    patch = patch.withThreadId('threadid-${0}');
    patch = patch.withMessageId('messageid-${0}');
    patch = patch.withSender('sender-${0}');
    patch = patch.withBody('body-${0}');
    patch = patch.withSentAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 603)),
    );
    return patch;
  }
}

class SupportMessageWireFixtures {
  SupportMessageWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SupportMessageMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('threadId'));
    maps.add(Map<String, Object?>.of(base)..['threadId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('messageId'));
    maps.add(Map<String, Object?>.of(base)..['messageId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sender'));
    maps.add(Map<String, Object?>.of(base)..['sender'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('body'));
    maps.add(Map<String, Object?>.of(base)..['body'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sentAt'));
    maps.add(Map<String, Object?>.of(base)..['sentAt'] = 'not-a-datetime');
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

/// Typed lenses over [SupportMessage] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SupportMessage.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SupportMessageLenses {
  const SupportMessageLenses();

  ZorphyLens<SupportMessage, String> get threadId =>
      const ZorphyLens<SupportMessage, String>(
        path: SupportMessage.threadIdPointer,
        get: _getThreadId,
        set: _setThreadId,
      );

  static String _getThreadId(SupportMessage root) => root.threadId;

  static SupportMessage _setThreadId(SupportMessage root, String value) =>
      root.copyWith(threadId: value);

  ZorphyLens<SupportMessage, String> get messageId =>
      const ZorphyLens<SupportMessage, String>(
        path: SupportMessage.messageIdPointer,
        get: _getMessageId,
        set: _setMessageId,
      );

  static String _getMessageId(SupportMessage root) => root.messageId;

  static SupportMessage _setMessageId(SupportMessage root, String value) =>
      root.copyWith(messageId: value);

  ZorphyLens<SupportMessage, String> get sender =>
      const ZorphyLens<SupportMessage, String>(
        path: SupportMessage.senderPointer,
        get: _getSender,
        set: _setSender,
      );

  static String _getSender(SupportMessage root) => root.sender;

  static SupportMessage _setSender(SupportMessage root, String value) =>
      root.copyWith(sender: value);

  ZorphyLens<SupportMessage, String> get body =>
      const ZorphyLens<SupportMessage, String>(
        path: SupportMessage.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static String _getBody(SupportMessage root) => root.body;

  static SupportMessage _setBody(SupportMessage root, String value) =>
      root.copyWith(body: value);

  ZorphyLens<SupportMessage, DateTime> get sentAt =>
      const ZorphyLens<SupportMessage, DateTime>(
        path: SupportMessage.sentAtPointer,
        get: _getSentAt,
        set: _setSentAt,
      );

  static DateTime _getSentAt(SupportMessage root) => root.sentAt;

  static SupportMessage _setSentAt(SupportMessage root, DateTime value) =>
      root.copyWith(sentAt: value);
}

/// Typed field descriptors over [SupportMessage] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SupportMessageFields.all`.
abstract final class SupportMessageFields {
  static const ZorphyField<SupportMessage, String> threadId =
      ZorphyField<SupportMessage, String>(
        name: 'threadId',
        jsonKey: 'threadId',
        pointer: SupportMessage.threadIdPointer,
        get: _getThreadId,
        set: _setThreadId,
      );

  static const ZorphyField<SupportMessage, String> messageId =
      ZorphyField<SupportMessage, String>(
        name: 'messageId',
        jsonKey: 'messageId',
        pointer: SupportMessage.messageIdPointer,
        get: _getMessageId,
        set: _setMessageId,
      );

  static const ZorphyField<SupportMessage, String> sender =
      ZorphyField<SupportMessage, String>(
        name: 'sender',
        jsonKey: 'sender',
        pointer: SupportMessage.senderPointer,
        get: _getSender,
        set: _setSender,
      );

  static const ZorphyField<SupportMessage, String> body =
      ZorphyField<SupportMessage, String>(
        name: 'body',
        jsonKey: 'body',
        pointer: SupportMessage.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static const ZorphyField<SupportMessage, DateTime> sentAt =
      ZorphyField<SupportMessage, DateTime>(
        name: 'sentAt',
        jsonKey: 'sentAt',
        pointer: SupportMessage.sentAtPointer,
        get: _getSentAt,
        set: _setSentAt,
      );

  static final List<ZorphyField<SupportMessage, Object?>> all =
      List.unmodifiable([
        threadId.asObject,
        messageId.asObject,
        sender.asObject,
        body.asObject,
        sentAt.asObject,
      ]);

  static const SupportMessageKeyField key = SupportMessageKeyField();

  static String _getThreadId(SupportMessage root) => root.threadId;

  static SupportMessage _setThreadId(SupportMessage root, String value) =>
      root.copyWith(threadId: value);

  static String _getMessageId(SupportMessage root) => root.messageId;

  static SupportMessage _setMessageId(SupportMessage root, String value) =>
      root.copyWith(messageId: value);

  static String _getSender(SupportMessage root) => root.sender;

  static SupportMessage _setSender(SupportMessage root, String value) =>
      root.copyWith(sender: value);

  static String _getBody(SupportMessage root) => root.body;

  static SupportMessage _setBody(SupportMessage root, String value) =>
      root.copyWith(body: value);

  static DateTime _getSentAt(SupportMessage root) => root.sentAt;

  static SupportMessage _setSentAt(SupportMessage root, DateTime value) =>
      root.copyWith(sentAt: value);
}

/// The composite principal-key field of [SupportMessage]
/// (zorphy#997).
final class SupportMessageKeyField {
  const SupportMessageKeyField();

  ZorphyFilter<SupportMessage> equals({
    required String threadId,
    required String messageId,
  }) {
    return ZorphyAnd<SupportMessage>(<ZorphyFilter<SupportMessage>>[
      SupportMessageFields.threadId.equals(threadId),
      SupportMessageFields.messageId.equals(messageId),
    ]);
  }

  ZorphyFilter<SupportMessage> isIn(Iterable<SupportMessageKey> keys) {
    return ZorphyOr<SupportMessage>([
      for (final key in keys)
        equals(threadId: key.threadId, messageId: key.messageId),
    ]);
  }

  ZorphyKeySort<SupportMessage> asc({bool nullsFirst = false}) {
    return ZorphyKeySort<SupportMessage>(
      components: [
        SupportMessageFields.threadId.asObject,
        SupportMessageFields.messageId.asObject,
      ],
      nullsFirst: nullsFirst,
    );
  }

  ZorphyKeySort<SupportMessage> desc({bool nullsFirst = false}) {
    return ZorphyKeySort<SupportMessage>(
      components: [
        SupportMessageFields.threadId.asObject,
        SupportMessageFields.messageId.asObject,
      ],
      descending: true,
      nullsFirst: nullsFirst,
    );
  }
}

/// The reflection-free descriptor for [SupportMessage] (issue #251).
final class _SupportMessageDescriptor
    implements ZorphyCompositeKeyDescriptor<SupportMessage, SupportMessageKey> {
  const _SupportMessageDescriptor._();

  String get typeName {
    return 'SupportMessage';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<SupportMessage, Object?>> get principalKeyFields {
    return [
      Field<SupportMessage, Object?>(
        'threadId',
        (entity) => entity.threadId,
        (entity, value) => entity.copyWith(threadId: value as String),
      ),
      Field<SupportMessage, Object?>(
        'messageId',
        (entity) => entity.messageId,
        (entity, value) => entity.copyWith(messageId: value as String),
      ),
    ];
  }

  Map<String, Object?> encodeKey(SupportMessage entity) {
    return <String, Object?>{
      'threadId': entity.threadId,
      'messageId': entity.messageId,
    };
  }

  ZorphyBoundaryResult<void> validateKey(SupportMessage entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'SupportMessage',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(SupportMessage entity) {
    return _keySegment('threadId', entity.threadId) +
        _keySegment('messageId', entity.messageId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  Object? keyComponent(SupportMessage entity, String field) {
    switch (field) {
      case 'threadId':
        return entity.threadId;
      case 'messageId':
        return entity.messageId;
    }
    return null;
  }

  ZorphyBoundaryResult<SupportMessageKey> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['threadId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: SupportMessage.threadIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    final c1 = key['messageId'];
    if (c1 is! String) {
      violations.add(
        FieldViolation(
          path: SupportMessage.messageIdPointer,
          expected: 'String',
          actual: c1 == null ? 'null' : c1.runtimeType.toString(),
          code: c1 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'SupportMessage',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk((threadId: c0 as String, messageId: c1 as String));
  }

  List<Field<SupportMessage, Object?>> get fields {
    return [
      Field<SupportMessage, Object?>(
        'threadId',
        (entity) => entity.threadId,
        (entity, value) => entity.copyWith(threadId: value as String),
      ),
      Field<SupportMessage, Object?>(
        'messageId',
        (entity) => entity.messageId,
        (entity, value) => entity.copyWith(messageId: value as String),
      ),
      Field<SupportMessage, Object?>(
        'sender',
        (entity) => entity.sender,
        (entity, value) => entity.copyWith(sender: value as String),
      ),
      Field<SupportMessage, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value as String),
      ),
      Field<SupportMessage, Object?>(
        'sentAt',
        (entity) => entity.sentAt,
        (entity, value) => entity.copyWith(sentAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<SupportMessage>> get indexes {
    return const <ZorphyIndex<SupportMessage>>[];
  }

  ZorphyPatch<SupportMessage> diff(
    SupportMessage previous,
    SupportMessage next,
  ) {
    return SupportMessagePatch.diff(previous, next);
  }

  SupportMessage applyPatch(
    SupportMessage entity,
    ZorphyPatch<SupportMessage> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(SupportMessage entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SupportMessage> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SupportMessage.fromWire(raw, mode: mode);
  }

  Field<SupportMessage, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<SupportMessage> a,
    ZorphyPatch<SupportMessage> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<SupportMessage> composePatches(
    ZorphyPatch<SupportMessage> base,
    ZorphyPatch<SupportMessage> next,
  ) {
    return base.compose(next);
  }
}
