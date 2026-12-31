// dart format width=80
part of 'tool_call.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ToolCall
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const ToolCall.fromTrusted({
    required this.toolCallId,
    required this.agentSessionId,
    required this.toolName,
    required this.argumentsJson,
    required this.state,
    this.outcomeJson,
  });

  final String toolCallId;

  final String agentSessionId;

  final String toolName;

  final String argumentsJson;

  final String state;

  final String? outcomeJson;

  static const ToolCallLenses lenses = ToolCallLenses();

  static const ZorphySingleKeyDescriptor<ToolCall> descriptor =
      _ToolCallDescriptor._();

  static const String toolCallIdPointer = '/toolCallId';

  static const String agentSessionIdPointer = '/agentSessionId';

  static const String toolNamePointer = '/toolName';

  static const String argumentsJsonPointer = '/argumentsJson';

  static const String statePointer = '/state';

  static const String outcomeJsonPointer = '/outcomeJson';

  ToolCallCopyWith get copyWith => _ToolCallCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ToolCall &&
        this.toolCallId == other.toolCallId &&
        this.agentSessionId == other.agentSessionId &&
        this.toolName == other.toolName &&
        this.argumentsJson == other.argumentsJson &&
        this.state == other.state &&
        this.outcomeJson == other.outcomeJson;
  }

  @override
  int get hashCode => Object.hashAll([
    toolCallId,
    agentSessionId,
    toolName,
    argumentsJson,
    state,
    outcomeJson,
  ]);

  @override
  String toString() =>
      'ToolCall(toolCallId: ${toolCallId}, agentSessionId: ${agentSessionId}, toolName: ${toolName}, argumentsJson: ${argumentsJson}, state: ${state}, outcomeJson: ${outcomeJson})';

  String get principalKey => toolCallId;

  static ZorphyBoundaryResult<ToolCall> fromWire(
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
      return BoundaryErr<ToolCall>(
        targetType: 'ToolCall',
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
          'toolCallId',
          'agentSessionId',
          'toolName',
          'argumentsJson',
          'state',
          'outcomeJson',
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
    final Object? raw_toolCallId = rawMap['toolCallId'];
    final String? _toolCallId = _boundaryAs<String>(
      raw_toolCallId,
      toolCallIdPointer,
      violations,
    );
    final Object? raw_agentSessionId = rawMap['agentSessionId'];
    final String? _agentSessionId = _boundaryAs<String>(
      raw_agentSessionId,
      agentSessionIdPointer,
      violations,
    );
    final Object? raw_toolName = rawMap['toolName'];
    final String? _toolName = _boundaryAs<String>(
      raw_toolName,
      toolNamePointer,
      violations,
    );
    final Object? raw_argumentsJson = rawMap['argumentsJson'];
    final String? _argumentsJson = _boundaryAs<String>(
      raw_argumentsJson,
      argumentsJsonPointer,
      violations,
    );
    final Object? raw_state = rawMap['state'];
    final String? _state = _boundaryAs<String>(
      raw_state,
      statePointer,
      violations,
    );
    final Object? raw_outcomeJson = rawMap['outcomeJson'];
    String? _outcomeJson;
    if (raw_outcomeJson != null) {
      _outcomeJson = _boundaryAs<String>(
        raw_outcomeJson,
        outcomeJsonPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ToolCall>(
        targetType: 'ToolCall',
        violations: violations,
      );
    }
    return BoundaryOk<ToolCall>(
      ToolCall.fromTrusted(
        toolCallId: _toolCallId!,
        agentSessionId: _agentSessionId!,
        toolName: _toolName!,
        argumentsJson: _argumentsJson!,
        state: _state!,
        outcomeJson: _outcomeJson,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ToolCall',
      );
    }
    final map = <String, Object?>{};
    map['toolCallId'] = this.toolCallId;
    map['agentSessionId'] = this.agentSessionId;
    map['toolName'] = this.toolName;
    map['argumentsJson'] = this.argumentsJson;
    map['state'] = this.state;
    final _outcomeJson = this.outcomeJson;
    if (_outcomeJson != null) {
      map['outcomeJson'] = _outcomeJson;
    }
    return map;
  }

  static ZorphyBoundaryResult<ToolCall> fromJson(Map<String, dynamic> json) {
    return ToolCall.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ToolCall].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ToolCall, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      toolCallIdPointer => ZorphyLens<ToolCall, Object?>(
        path: toolCallIdPointer,
        get: (root) => root.toolCallId,
        set: (root, value) => root.copyWith(toolCallId: value as String),
      ),
      agentSessionIdPointer => ZorphyLens<ToolCall, Object?>(
        path: agentSessionIdPointer,
        get: (root) => root.agentSessionId,
        set: (root, value) => root.copyWith(agentSessionId: value as String),
      ),
      toolNamePointer => ZorphyLens<ToolCall, Object?>(
        path: toolNamePointer,
        get: (root) => root.toolName,
        set: (root, value) => root.copyWith(toolName: value as String),
      ),
      argumentsJsonPointer => ZorphyLens<ToolCall, Object?>(
        path: argumentsJsonPointer,
        get: (root) => root.argumentsJson,
        set: (root, value) => root.copyWith(argumentsJson: value as String),
      ),
      statePointer => ZorphyLens<ToolCall, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as String),
      ),
      outcomeJsonPointer => ZorphyLens<ToolCall, Object?>(
        path: outcomeJsonPointer,
        get: (root) => root.outcomeJson,
        set: (root, value) => root.copyWith(outcomeJson: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ToolCallCopyWith {
  ToolCall call({
    String? toolCallId,
    String? agentSessionId,
    String? toolName,
    String? argumentsJson,
    String? state,
    Object? outcomeJson = _sentinel,
  });
}

final class _ToolCallCopyWith implements ToolCallCopyWith {
  const _ToolCallCopyWith(this._value);

  final ToolCall _value;

  @override
  ToolCall call({
    Object? toolCallId,
    Object? agentSessionId,
    Object? toolName,
    Object? argumentsJson,
    Object? state,
    Object? outcomeJson = _sentinel,
  }) {
    _value;
    return ToolCall.fromTrusted(
      toolCallId: toolCallId == null ? _value.toolCallId : toolCallId as String,
      agentSessionId: agentSessionId == null
          ? _value.agentSessionId
          : agentSessionId as String,
      toolName: toolName == null ? _value.toolName : toolName as String,
      argumentsJson: argumentsJson == null
          ? _value.argumentsJson
          : argumentsJson as String,
      state: state == null ? _value.state : state as String,
      outcomeJson: _zorphyCopyWithIdentical(outcomeJson, _sentinel)
          ? _value.outcomeJson
          : outcomeJson as String?,
    );
  }
}

final class ToolCallPatch implements ZorphyPatch<ToolCall> {
  ToolCallPatch({
    PatchValue<String> toolCallId = const PatchValue.unchanged(),
    PatchValue<String> agentSessionId = const PatchValue.unchanged(),
    PatchValue<String> toolName = const PatchValue.unchanged(),
    PatchValue<String> argumentsJson = const PatchValue.unchanged(),
    PatchValue<String> state = const PatchValue.unchanged(),
    PatchValue<String?> outcomeJson = const PatchValue.unchanged(),
  }) : toolCallId = toolCallId,
       agentSessionId = agentSessionId,
       toolName = toolName,
       argumentsJson = argumentsJson,
       state = state,
       outcomeJson = outcomeJson;

  final PatchValue<String> toolCallId;

  final PatchValue<String> agentSessionId;

  final PatchValue<String> toolName;

  final PatchValue<String> argumentsJson;

  final PatchValue<String> state;

  final PatchValue<String?> outcomeJson;

  ToolCallPatch withToolCallId(String value) {
    return ToolCallPatch(
      toolCallId: PatchValue.set(value),
      agentSessionId: this.agentSessionId,
      toolName: this.toolName,
      argumentsJson: this.argumentsJson,
      state: this.state,
      outcomeJson: this.outcomeJson,
    );
  }

  ToolCallPatch withAgentSessionId(String value) {
    return ToolCallPatch(
      toolCallId: this.toolCallId,
      agentSessionId: PatchValue.set(value),
      toolName: this.toolName,
      argumentsJson: this.argumentsJson,
      state: this.state,
      outcomeJson: this.outcomeJson,
    );
  }

  ToolCallPatch withToolName(String value) {
    return ToolCallPatch(
      toolCallId: this.toolCallId,
      agentSessionId: this.agentSessionId,
      toolName: PatchValue.set(value),
      argumentsJson: this.argumentsJson,
      state: this.state,
      outcomeJson: this.outcomeJson,
    );
  }

  ToolCallPatch withArgumentsJson(String value) {
    return ToolCallPatch(
      toolCallId: this.toolCallId,
      agentSessionId: this.agentSessionId,
      toolName: this.toolName,
      argumentsJson: PatchValue.set(value),
      state: this.state,
      outcomeJson: this.outcomeJson,
    );
  }

  ToolCallPatch withState(String value) {
    return ToolCallPatch(
      toolCallId: this.toolCallId,
      agentSessionId: this.agentSessionId,
      toolName: this.toolName,
      argumentsJson: this.argumentsJson,
      state: PatchValue.set(value),
      outcomeJson: this.outcomeJson,
    );
  }

  ToolCallPatch withOutcomeJson(String? value) {
    return ToolCallPatch(
      toolCallId: this.toolCallId,
      agentSessionId: this.agentSessionId,
      toolName: this.toolName,
      argumentsJson: this.argumentsJson,
      state: this.state,
      outcomeJson: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return toolCallId.isUnchanged &&
        agentSessionId.isUnchanged &&
        toolName.isUnchanged &&
        argumentsJson.isUnchanged &&
        state.isUnchanged &&
        outcomeJson.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.toolCallId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ToolCall.toolCallIdPointer
            : '${ToolCall.toolCallIdPointer}$pointer',
      );
    }
    for (final pointer in this.agentSessionId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ToolCall.agentSessionIdPointer
            : '${ToolCall.agentSessionIdPointer}$pointer',
      );
    }
    for (final pointer in this.toolName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ToolCall.toolNamePointer
            : '${ToolCall.toolNamePointer}$pointer',
      );
    }
    for (final pointer in this.argumentsJson.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ToolCall.argumentsJsonPointer
            : '${ToolCall.argumentsJsonPointer}$pointer',
      );
    }
    for (final pointer in this.state.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ToolCall.statePointer
            : '${ToolCall.statePointer}$pointer',
      );
    }
    for (final pointer in this.outcomeJson.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ToolCall.outcomeJsonPointer
            : '${ToolCall.outcomeJsonPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ToolCall apply(covariant ToolCall target) {
    if (isEmpty) return target;
    return target.copyWith(
      toolCallId: this.toolCallId.isUnchanged
          ? target.toolCallId
          : this.toolCallId.valueOrNull,
      agentSessionId: this.agentSessionId.isUnchanged
          ? target.agentSessionId
          : this.agentSessionId.valueOrNull,
      toolName: this.toolName.isUnchanged
          ? target.toolName
          : this.toolName.valueOrNull,
      argumentsJson: this.argumentsJson.isUnchanged
          ? target.argumentsJson
          : this.argumentsJson.valueOrNull,
      state: this.state.isUnchanged ? target.state : this.state.valueOrNull,
      outcomeJson: this.outcomeJson.isUnchanged
          ? target.outcomeJson
          : this.outcomeJson.valueOrNull,
    );
  }

  @override
  ToolCallPatch compose(ZorphyPatch<ToolCall> next) {
    if (next.isEmpty) return this;
    if (next is! ToolCallPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ToolCallPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ToolCallPatch(
      toolCallId: next.toolCallId.isUnchanged
          ? this.toolCallId
          : next.toolCallId,
      agentSessionId: next.agentSessionId.isUnchanged
          ? this.agentSessionId
          : next.agentSessionId,
      toolName: next.toolName.isUnchanged ? this.toolName : next.toolName,
      argumentsJson: next.argumentsJson.isUnchanged
          ? this.argumentsJson
          : next.argumentsJson,
      state: next.state.isUnchanged ? this.state : next.state,
      outcomeJson: next.outcomeJson.isUnchanged
          ? this.outcomeJson
          : next.outcomeJson,
    );
  }

  @override
  ToolCallPatch invert(ToolCall before) {
    return ToolCallPatch(
      toolCallId: this.toolCallId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.toolCallId),
      agentSessionId: this.agentSessionId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.agentSessionId),
      toolName: this.toolName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.toolName),
      argumentsJson: this.argumentsJson.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.argumentsJson),
      state: this.state.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.state),
      outcomeJson: this.outcomeJson.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.outcomeJson),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.toolCallId.isSet) wire['toolCallId'] = this.toolCallId.valueOrNull;
    if (this.agentSessionId.isSet)
      wire['agentSessionId'] = this.agentSessionId.valueOrNull;
    if (this.toolName.isSet) wire['toolName'] = this.toolName.valueOrNull;
    if (this.argumentsJson.isSet)
      wire['argumentsJson'] = this.argumentsJson.valueOrNull;
    if (this.state.isSet) wire['state'] = this.state.valueOrNull;
    if (this.outcomeJson.isSet)
      wire['outcomeJson'] = this.outcomeJson.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ToolCall',
      'patchKind': 'ToolCall',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ToolCallPatch diff(ToolCall previous, ToolCall next) {
    if (identical(previous, next)) return ToolCallPatch();
    final patch_toolCallId = previous.toolCallId != next.toolCallId
        ? PatchValue<String>.set(next.toolCallId)
        : const PatchValue<String>.unchanged();
    final patch_agentSessionId = previous.agentSessionId != next.agentSessionId
        ? PatchValue<String>.set(next.agentSessionId)
        : const PatchValue<String>.unchanged();
    final patch_toolName = previous.toolName != next.toolName
        ? PatchValue<String>.set(next.toolName)
        : const PatchValue<String>.unchanged();
    final patch_argumentsJson = previous.argumentsJson != next.argumentsJson
        ? PatchValue<String>.set(next.argumentsJson)
        : const PatchValue<String>.unchanged();
    final patch_state = previous.state != next.state
        ? PatchValue<String>.set(next.state)
        : const PatchValue<String>.unchanged();
    final patch_outcomeJson = previous.outcomeJson != next.outcomeJson
        ? PatchValue<String?>.set(next.outcomeJson)
        : const PatchValue<String?>.unchanged();
    return ToolCallPatch(
      toolCallId: patch_toolCallId,
      agentSessionId: patch_agentSessionId,
      toolName: patch_toolName,
      argumentsJson: patch_argumentsJson,
      state: patch_state,
      outcomeJson: patch_outcomeJson,
    );
  }

  static ZorphyBoundaryResult<ToolCallPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? toolCallIdValue;
    if (ops != null && ops.containsKey('toolCallId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['toolCallId'],
        '$prefix/toolCallId',
        violations,
      );
      toolCallIdValue = (() {
        final toolCallIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/toolCallId',
          violations,
        );
        return toolCallIdDecoded == null
            ? null
            : PatchValue<String>.set(toolCallIdDecoded);
      })();
    }
    PatchValue<String>? agentSessionIdValue;
    if (ops != null && ops.containsKey('agentSessionId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['agentSessionId'],
        '$prefix/agentSessionId',
        violations,
      );
      agentSessionIdValue = (() {
        final agentSessionIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/agentSessionId',
          violations,
        );
        return agentSessionIdDecoded == null
            ? null
            : PatchValue<String>.set(agentSessionIdDecoded);
      })();
    }
    PatchValue<String>? toolNameValue;
    if (ops != null && ops.containsKey('toolName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['toolName'],
        '$prefix/toolName',
        violations,
      );
      toolNameValue = (() {
        final toolNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/toolName',
          violations,
        );
        return toolNameDecoded == null
            ? null
            : PatchValue<String>.set(toolNameDecoded);
      })();
    }
    PatchValue<String>? argumentsJsonValue;
    if (ops != null && ops.containsKey('argumentsJson')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['argumentsJson'],
        '$prefix/argumentsJson',
        violations,
      );
      argumentsJsonValue = (() {
        final argumentsJsonDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/argumentsJson',
          violations,
        );
        return argumentsJsonDecoded == null
            ? null
            : PatchValue<String>.set(argumentsJsonDecoded);
      })();
    }
    PatchValue<String>? stateValue;
    if (ops != null && ops.containsKey('state')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['state'],
        '$prefix/state',
        violations,
      );
      stateValue = (() {
        final stateDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/state',
          violations,
        );
        return stateDecoded == null
            ? null
            : PatchValue<String>.set(stateDecoded);
      })();
    }
    PatchValue<String?>? outcomeJsonValue;
    if (ops != null && ops.containsKey('outcomeJson')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['outcomeJson'],
        '$prefix/outcomeJson',
        violations,
      );
      outcomeJsonValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final outcomeJsonDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/outcomeJson',
          violations,
        );
        return outcomeJsonDecoded == null
            ? null
            : PatchValue<String?>.set(outcomeJsonDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ToolCallPatch>(
        targetType: 'ToolCallPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ToolCallPatch>(
      ToolCallPatch(
        toolCallId: toolCallIdValue ?? const PatchValue<String>.unchanged(),
        agentSessionId:
            agentSessionIdValue ?? const PatchValue<String>.unchanged(),
        toolName: toolNameValue ?? const PatchValue<String>.unchanged(),
        argumentsJson:
            argumentsJsonValue ?? const PatchValue<String>.unchanged(),
        state: stateValue ?? const PatchValue<String>.unchanged(),
        outcomeJson: outcomeJsonValue ?? const PatchValue<String?>.unchanged(),
      ),
    );
  }
}

class ToolCallMockData {
  ToolCallMockData._();

  static ToolCall single({int seed = 0, int depth = 0}) {
    return ToolCall.fromTrusted(
      toolCallId: 'toolcallid-${seed}',
      agentSessionId: 'agentsessionid-${seed}',
      toolName: 'toolname-${seed}',
      argumentsJson: 'argumentsjson-${seed}',
      state: 'state-${seed}',
      outcomeJson: 'outcomejson-${seed}',
    );
  }

  static ToolCall? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ToolCall> list({int count = 10}) {
    return List<ToolCall>.generate(count, (index) => single(seed: index));
  }

  static ToolCallPatch samplePatch() {
    var patch = ToolCallPatch();
    patch = patch.withToolCallId('toolcallid-${0}');
    patch = patch.withAgentSessionId('agentsessionid-${0}');
    patch = patch.withToolName('toolname-${0}');
    patch = patch.withArgumentsJson('argumentsjson-${0}');
    patch = patch.withState('state-${0}');
    patch = patch.withOutcomeJson('outcomejson-${0}');
    return patch;
  }
}

class ToolCallWireFixtures {
  ToolCallWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ToolCallMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('toolCallId'));
    maps.add(Map<String, Object?>.of(base)..['toolCallId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('agentSessionId'));
    maps.add(Map<String, Object?>.of(base)..['agentSessionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('toolName'));
    maps.add(Map<String, Object?>.of(base)..['toolName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('argumentsJson'));
    maps.add(Map<String, Object?>.of(base)..['argumentsJson'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('state'));
    maps.add(Map<String, Object?>.of(base)..['state'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['outcomeJson'] = 12345);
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

/// Typed lenses over [ToolCall] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ToolCall.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ToolCallLenses {
  const ToolCallLenses();

  ZorphyLens<ToolCall, String> get toolCallId =>
      const ZorphyLens<ToolCall, String>(
        path: ToolCall.toolCallIdPointer,
        get: _getToolCallId,
        set: _setToolCallId,
      );

  static String _getToolCallId(ToolCall root) => root.toolCallId;

  static ToolCall _setToolCallId(ToolCall root, String value) =>
      root.copyWith(toolCallId: value);

  ZorphyLens<ToolCall, String> get agentSessionId =>
      const ZorphyLens<ToolCall, String>(
        path: ToolCall.agentSessionIdPointer,
        get: _getAgentSessionId,
        set: _setAgentSessionId,
      );

  static String _getAgentSessionId(ToolCall root) => root.agentSessionId;

  static ToolCall _setAgentSessionId(ToolCall root, String value) =>
      root.copyWith(agentSessionId: value);

  ZorphyLens<ToolCall, String> get toolName =>
      const ZorphyLens<ToolCall, String>(
        path: ToolCall.toolNamePointer,
        get: _getToolName,
        set: _setToolName,
      );

  static String _getToolName(ToolCall root) => root.toolName;

  static ToolCall _setToolName(ToolCall root, String value) =>
      root.copyWith(toolName: value);

  ZorphyLens<ToolCall, String> get argumentsJson =>
      const ZorphyLens<ToolCall, String>(
        path: ToolCall.argumentsJsonPointer,
        get: _getArgumentsJson,
        set: _setArgumentsJson,
      );

  static String _getArgumentsJson(ToolCall root) => root.argumentsJson;

  static ToolCall _setArgumentsJson(ToolCall root, String value) =>
      root.copyWith(argumentsJson: value);

  ZorphyLens<ToolCall, String> get state => const ZorphyLens<ToolCall, String>(
    path: ToolCall.statePointer,
    get: _getState,
    set: _setState,
  );

  static String _getState(ToolCall root) => root.state;

  static ToolCall _setState(ToolCall root, String value) =>
      root.copyWith(state: value);

  ZorphyLens<ToolCall, String?> get outcomeJson =>
      const ZorphyLens<ToolCall, String?>(
        path: ToolCall.outcomeJsonPointer,
        get: _getOutcomeJson,
        set: _setOutcomeJson,
      );

  static String? _getOutcomeJson(ToolCall root) => root.outcomeJson;

  static ToolCall _setOutcomeJson(ToolCall root, String? value) =>
      root.copyWith(outcomeJson: value);
}

/// Typed field descriptors over [ToolCall] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ToolCallFields.all`.
abstract final class ToolCallFields {
  static const ZorphyField<ToolCall, String> toolCallId =
      ZorphyField<ToolCall, String>(
        name: 'toolCallId',
        jsonKey: 'toolCallId',
        pointer: ToolCall.toolCallIdPointer,
        get: _getToolCallId,
        set: _setToolCallId,
      );

  static const ZorphyField<ToolCall, String> agentSessionId =
      ZorphyField<ToolCall, String>(
        name: 'agentSessionId',
        jsonKey: 'agentSessionId',
        pointer: ToolCall.agentSessionIdPointer,
        get: _getAgentSessionId,
        set: _setAgentSessionId,
      );

  static const ZorphyField<ToolCall, String> toolName =
      ZorphyField<ToolCall, String>(
        name: 'toolName',
        jsonKey: 'toolName',
        pointer: ToolCall.toolNamePointer,
        get: _getToolName,
        set: _setToolName,
      );

  static const ZorphyField<ToolCall, String> argumentsJson =
      ZorphyField<ToolCall, String>(
        name: 'argumentsJson',
        jsonKey: 'argumentsJson',
        pointer: ToolCall.argumentsJsonPointer,
        get: _getArgumentsJson,
        set: _setArgumentsJson,
      );

  static const ZorphyField<ToolCall, String> state =
      ZorphyField<ToolCall, String>(
        name: 'state',
        jsonKey: 'state',
        pointer: ToolCall.statePointer,
        get: _getState,
        set: _setState,
      );

  static const ZorphyField<ToolCall, String?> outcomeJson =
      ZorphyField<ToolCall, String?>(
        name: 'outcomeJson',
        jsonKey: 'outcomeJson',
        pointer: ToolCall.outcomeJsonPointer,
        get: _getOutcomeJson,
        set: _setOutcomeJson,
      );

  static final List<ZorphyField<ToolCall, Object?>> all = List.unmodifiable([
    toolCallId.asObject,
    agentSessionId.asObject,
    toolName.asObject,
    argumentsJson.asObject,
    state.asObject,
    outcomeJson.asObject,
  ]);

  static String _getToolCallId(ToolCall root) => root.toolCallId;

  static ToolCall _setToolCallId(ToolCall root, String value) =>
      root.copyWith(toolCallId: value);

  static String _getAgentSessionId(ToolCall root) => root.agentSessionId;

  static ToolCall _setAgentSessionId(ToolCall root, String value) =>
      root.copyWith(agentSessionId: value);

  static String _getToolName(ToolCall root) => root.toolName;

  static ToolCall _setToolName(ToolCall root, String value) =>
      root.copyWith(toolName: value);

  static String _getArgumentsJson(ToolCall root) => root.argumentsJson;

  static ToolCall _setArgumentsJson(ToolCall root, String value) =>
      root.copyWith(argumentsJson: value);

  static String _getState(ToolCall root) => root.state;

  static ToolCall _setState(ToolCall root, String value) =>
      root.copyWith(state: value);

  static String? _getOutcomeJson(ToolCall root) => root.outcomeJson;

  static ToolCall _setOutcomeJson(ToolCall root, String? value) =>
      root.copyWith(outcomeJson: value);
}

/// The reflection-free descriptor for [ToolCall] (issue #251).
final class _ToolCallDescriptor
    implements
        ZorphySingleKeyDescriptor<ToolCall>,
        ZorphyPatchWireDecodable<ToolCall>,
        ZorphyKeyMapDigestible<ToolCall>,
        ZorphySingleKeyDigestible<ToolCall> {
  const _ToolCallDescriptor._();

  String get typeName {
    return 'ToolCall';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ToolCall, Object?>> get principalKeyFields {
    return [
      Field<ToolCall, Object?>(
        'toolCallId',
        (entity) => entity.toolCallId,
        (entity, value) => entity.copyWith(toolCallId: value as String),
      ),
    ];
  }

  Field<ToolCall, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ToolCall entity) {
    return <String, Object?>{'toolCallId': entity.toolCallId};
  }

  ZorphyBoundaryResult<void> validateKey(ToolCall entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ToolCall',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ToolCall entity) {
    return _keySegment('toolCallId', entity.toolCallId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'toolCallId', 'expected String');
    }
    return _keySegment('toolCallId', key);
  }

  Object? keyComponent(ToolCall entity, String field) {
    switch (field) {
      case 'toolCallId':
        return entity.toolCallId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['toolCallId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ToolCall.toolCallIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ToolCall',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<ToolCall, Object?>> get fields {
    return [
      Field<ToolCall, Object?>(
        'toolCallId',
        (entity) => entity.toolCallId,
        (entity, value) => entity.copyWith(toolCallId: value as String),
      ),
      Field<ToolCall, Object?>(
        'agentSessionId',
        (entity) => entity.agentSessionId,
        (entity, value) => entity.copyWith(agentSessionId: value as String),
      ),
      Field<ToolCall, Object?>(
        'toolName',
        (entity) => entity.toolName,
        (entity, value) => entity.copyWith(toolName: value as String),
      ),
      Field<ToolCall, Object?>(
        'argumentsJson',
        (entity) => entity.argumentsJson,
        (entity, value) => entity.copyWith(argumentsJson: value as String),
      ),
      Field<ToolCall, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as String),
      ),
      Field<ToolCall, Object?>(
        'outcomeJson',
        (entity) => entity.outcomeJson,
        (entity, value) => entity.copyWith(outcomeJson: value as String?),
      ),
    ];
  }

  List<ZorphyIndex<ToolCall>> get indexes {
    return const <ZorphyIndex<ToolCall>>[];
  }

  ZorphyPatch<ToolCall> diff(ToolCall previous, ToolCall next) {
    return ToolCallPatch.diff(previous, next);
  }

  ToolCall applyPatch(ToolCall entity, ZorphyPatch<ToolCall> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ToolCall entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ToolCall> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ToolCall.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ToolCall>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ToolCallPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ToolCall>>>(
          (value) => BoundaryOk<ZorphyPatch<ToolCall>>(value),
          (error) => BoundaryErr<ZorphyPatch<ToolCall>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('toolCallId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(ToolCall entity) {
    return entity.toolCallId;
  }

  Field<ToolCall, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ToolCall> a,
    ZorphyPatch<ToolCall> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ToolCall> composePatches(
    ZorphyPatch<ToolCall> base,
    ZorphyPatch<ToolCall> next,
  ) {
    return base.compose(next);
  }
}
