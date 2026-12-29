// dart format width=80
part of 'agent_session.dart';

// ignore_for_file: type=lint
final class AgentSession
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const AgentSession.fromTrusted({
    required this.agentSessionId,
    required this.persona,
    required this.marketCode,
    required this.currencyCode,
    required this.costSpentMinor,
    required this.costCapMinor,
    required this.startedAt,
  });

  final String agentSessionId;

  final String persona;

  final String marketCode;

  final String currencyCode;

  final int costSpentMinor;

  final int costCapMinor;

  final DateTime startedAt;

  static const AgentSessionLenses lenses = AgentSessionLenses();

  static const ZorphySingleKeyDescriptor<AgentSession> descriptor =
      _AgentSessionDescriptor._();

  static const String agentSessionIdPointer = '/agentSessionId';

  static const String personaPointer = '/persona';

  static const String marketCodePointer = '/marketCode';

  static const String currencyCodePointer = '/currencyCode';

  static const String costSpentMinorPointer = '/costSpentMinor';

  static const String costCapMinorPointer = '/costCapMinor';

  static const String startedAtPointer = '/startedAt';

  AgentSessionCopyWith get copyWith => _AgentSessionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AgentSession &&
        this.agentSessionId == other.agentSessionId &&
        this.persona == other.persona &&
        this.marketCode == other.marketCode &&
        this.currencyCode == other.currencyCode &&
        this.costSpentMinor == other.costSpentMinor &&
        this.costCapMinor == other.costCapMinor &&
        this.startedAt == other.startedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    agentSessionId,
    persona,
    marketCode,
    currencyCode,
    costSpentMinor,
    costCapMinor,
    startedAt,
  ]);

  @override
  String toString() =>
      'AgentSession(agentSessionId: ${agentSessionId}, persona: ${persona}, marketCode: ${marketCode}, currencyCode: ${currencyCode}, costSpentMinor: ${costSpentMinor}, costCapMinor: ${costCapMinor}, startedAt: ${startedAt})';

  String get principalKey => agentSessionId;

  static ZorphyBoundaryResult<AgentSession> fromWire(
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
      return BoundaryErr<AgentSession>(
        targetType: 'AgentSession',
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
          'agentSessionId',
          'persona',
          'marketCode',
          'currencyCode',
          'costSpentMinor',
          'costCapMinor',
          'startedAt',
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
    final Object? raw_agentSessionId = rawMap['agentSessionId'];
    final String? _agentSessionId = _boundaryAs<String>(
      raw_agentSessionId,
      agentSessionIdPointer,
      violations,
    );
    final Object? raw_persona = rawMap['persona'];
    final String? _persona = _boundaryAs<String>(
      raw_persona,
      personaPointer,
      violations,
    );
    final Object? raw_marketCode = rawMap['marketCode'];
    final String? _marketCode = _boundaryAs<String>(
      raw_marketCode,
      marketCodePointer,
      violations,
    );
    final Object? raw_currencyCode = rawMap['currencyCode'];
    final String? _currencyCode = _boundaryAs<String>(
      raw_currencyCode,
      currencyCodePointer,
      violations,
    );
    final Object? raw_costSpentMinor = rawMap['costSpentMinor'];
    final int? _costSpentMinor = _boundaryAs<int>(
      raw_costSpentMinor,
      costSpentMinorPointer,
      violations,
    );
    final Object? raw_costCapMinor = rawMap['costCapMinor'];
    final int? _costCapMinor = _boundaryAs<int>(
      raw_costCapMinor,
      costCapMinorPointer,
      violations,
    );
    final Object? raw_startedAt = rawMap['startedAt'];
    final DateTime? _startedAt = _boundaryDateTime(
      raw_startedAt,
      startedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<AgentSession>(
        targetType: 'AgentSession',
        violations: violations,
      );
    }
    return BoundaryOk<AgentSession>(
      AgentSession.fromTrusted(
        agentSessionId: _agentSessionId!,
        persona: _persona!,
        marketCode: _marketCode!,
        currencyCode: _currencyCode!,
        costSpentMinor: _costSpentMinor!,
        costCapMinor: _costCapMinor!,
        startedAt: _startedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AgentSession',
      );
    }
    final map = <String, Object?>{};
    map['agentSessionId'] = this.agentSessionId;
    map['persona'] = this.persona;
    map['marketCode'] = this.marketCode;
    map['currencyCode'] = this.currencyCode;
    map['costSpentMinor'] = this.costSpentMinor;
    map['costCapMinor'] = this.costCapMinor;
    map['startedAt'] = this.startedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<AgentSession> fromJson(
    Map<String, dynamic> json,
  ) {
    return AgentSession.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AgentSession].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AgentSession, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      agentSessionIdPointer => ZorphyLens<AgentSession, Object?>(
        path: agentSessionIdPointer,
        get: (root) => root.agentSessionId,
        set: (root, value) => root.copyWith(agentSessionId: value as String),
      ),
      personaPointer => ZorphyLens<AgentSession, Object?>(
        path: personaPointer,
        get: (root) => root.persona,
        set: (root, value) => root.copyWith(persona: value as String),
      ),
      marketCodePointer => ZorphyLens<AgentSession, Object?>(
        path: marketCodePointer,
        get: (root) => root.marketCode,
        set: (root, value) => root.copyWith(marketCode: value as String),
      ),
      currencyCodePointer => ZorphyLens<AgentSession, Object?>(
        path: currencyCodePointer,
        get: (root) => root.currencyCode,
        set: (root, value) => root.copyWith(currencyCode: value as String),
      ),
      costSpentMinorPointer => ZorphyLens<AgentSession, Object?>(
        path: costSpentMinorPointer,
        get: (root) => root.costSpentMinor,
        set: (root, value) => root.copyWith(costSpentMinor: value as int),
      ),
      costCapMinorPointer => ZorphyLens<AgentSession, Object?>(
        path: costCapMinorPointer,
        get: (root) => root.costCapMinor,
        set: (root, value) => root.copyWith(costCapMinor: value as int),
      ),
      startedAtPointer => ZorphyLens<AgentSession, Object?>(
        path: startedAtPointer,
        get: (root) => root.startedAt,
        set: (root, value) => root.copyWith(startedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class AgentSessionCopyWith {
  AgentSession call({
    String? agentSessionId,
    String? persona,
    String? marketCode,
    String? currencyCode,
    int? costSpentMinor,
    int? costCapMinor,
    DateTime? startedAt,
  });
}

final class _AgentSessionCopyWith implements AgentSessionCopyWith {
  const _AgentSessionCopyWith(this._value);

  final AgentSession _value;

  @override
  AgentSession call({
    Object? agentSessionId,
    Object? persona,
    Object? marketCode,
    Object? currencyCode,
    Object? costSpentMinor,
    Object? costCapMinor,
    Object? startedAt,
  }) {
    _value;
    return AgentSession.fromTrusted(
      agentSessionId: agentSessionId == null
          ? _value.agentSessionId
          : agentSessionId as String,
      persona: persona == null ? _value.persona : persona as String,
      marketCode: marketCode == null ? _value.marketCode : marketCode as String,
      currencyCode: currencyCode == null
          ? _value.currencyCode
          : currencyCode as String,
      costSpentMinor: costSpentMinor == null
          ? _value.costSpentMinor
          : costSpentMinor as int,
      costCapMinor: costCapMinor == null
          ? _value.costCapMinor
          : costCapMinor as int,
      startedAt: startedAt == null ? _value.startedAt : startedAt as DateTime,
    );
  }
}

final class AgentSessionPatch implements ZorphyPatch<AgentSession> {
  AgentSessionPatch({
    PatchValue<String> agentSessionId = const PatchValue.unchanged(),
    PatchValue<String> persona = const PatchValue.unchanged(),
    PatchValue<String> marketCode = const PatchValue.unchanged(),
    PatchValue<String> currencyCode = const PatchValue.unchanged(),
    PatchValue<int> costSpentMinor = const PatchValue.unchanged(),
    PatchValue<int> costCapMinor = const PatchValue.unchanged(),
    PatchValue<DateTime> startedAt = const PatchValue.unchanged(),
  }) : agentSessionId = agentSessionId,
       persona = persona,
       marketCode = marketCode,
       currencyCode = currencyCode,
       costSpentMinor = costSpentMinor,
       costCapMinor = costCapMinor,
       startedAt = startedAt;

  final PatchValue<String> agentSessionId;

  final PatchValue<String> persona;

  final PatchValue<String> marketCode;

  final PatchValue<String> currencyCode;

  final PatchValue<int> costSpentMinor;

  final PatchValue<int> costCapMinor;

  final PatchValue<DateTime> startedAt;

  AgentSessionPatch withAgentSessionId(String value) {
    return AgentSessionPatch(
      agentSessionId: PatchValue.set(value),
      persona: this.persona,
      marketCode: this.marketCode,
      currencyCode: this.currencyCode,
      costSpentMinor: this.costSpentMinor,
      costCapMinor: this.costCapMinor,
      startedAt: this.startedAt,
    );
  }

  AgentSessionPatch withPersona(String value) {
    return AgentSessionPatch(
      agentSessionId: this.agentSessionId,
      persona: PatchValue.set(value),
      marketCode: this.marketCode,
      currencyCode: this.currencyCode,
      costSpentMinor: this.costSpentMinor,
      costCapMinor: this.costCapMinor,
      startedAt: this.startedAt,
    );
  }

  AgentSessionPatch withMarketCode(String value) {
    return AgentSessionPatch(
      agentSessionId: this.agentSessionId,
      persona: this.persona,
      marketCode: PatchValue.set(value),
      currencyCode: this.currencyCode,
      costSpentMinor: this.costSpentMinor,
      costCapMinor: this.costCapMinor,
      startedAt: this.startedAt,
    );
  }

  AgentSessionPatch withCurrencyCode(String value) {
    return AgentSessionPatch(
      agentSessionId: this.agentSessionId,
      persona: this.persona,
      marketCode: this.marketCode,
      currencyCode: PatchValue.set(value),
      costSpentMinor: this.costSpentMinor,
      costCapMinor: this.costCapMinor,
      startedAt: this.startedAt,
    );
  }

  AgentSessionPatch withCostSpentMinor(int value) {
    return AgentSessionPatch(
      agentSessionId: this.agentSessionId,
      persona: this.persona,
      marketCode: this.marketCode,
      currencyCode: this.currencyCode,
      costSpentMinor: PatchValue.set(value),
      costCapMinor: this.costCapMinor,
      startedAt: this.startedAt,
    );
  }

  AgentSessionPatch withCostCapMinor(int value) {
    return AgentSessionPatch(
      agentSessionId: this.agentSessionId,
      persona: this.persona,
      marketCode: this.marketCode,
      currencyCode: this.currencyCode,
      costSpentMinor: this.costSpentMinor,
      costCapMinor: PatchValue.set(value),
      startedAt: this.startedAt,
    );
  }

  AgentSessionPatch withStartedAt(DateTime value) {
    return AgentSessionPatch(
      agentSessionId: this.agentSessionId,
      persona: this.persona,
      marketCode: this.marketCode,
      currencyCode: this.currencyCode,
      costSpentMinor: this.costSpentMinor,
      costCapMinor: this.costCapMinor,
      startedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return agentSessionId.isUnchanged &&
        persona.isUnchanged &&
        marketCode.isUnchanged &&
        currencyCode.isUnchanged &&
        costSpentMinor.isUnchanged &&
        costCapMinor.isUnchanged &&
        startedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.agentSessionId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AgentSession.agentSessionIdPointer
            : '${AgentSession.agentSessionIdPointer}$pointer',
      );
    }
    for (final pointer in this.persona.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AgentSession.personaPointer
            : '${AgentSession.personaPointer}$pointer',
      );
    }
    for (final pointer in this.marketCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AgentSession.marketCodePointer
            : '${AgentSession.marketCodePointer}$pointer',
      );
    }
    for (final pointer in this.currencyCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AgentSession.currencyCodePointer
            : '${AgentSession.currencyCodePointer}$pointer',
      );
    }
    for (final pointer in this.costSpentMinor.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AgentSession.costSpentMinorPointer
            : '${AgentSession.costSpentMinorPointer}$pointer',
      );
    }
    for (final pointer in this.costCapMinor.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AgentSession.costCapMinorPointer
            : '${AgentSession.costCapMinorPointer}$pointer',
      );
    }
    for (final pointer in this.startedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AgentSession.startedAtPointer
            : '${AgentSession.startedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  AgentSession apply(covariant AgentSession target) {
    if (isEmpty) return target;
    return target.copyWith(
      agentSessionId: this.agentSessionId.isUnchanged
          ? target.agentSessionId
          : this.agentSessionId.valueOrNull,
      persona: this.persona.isUnchanged
          ? target.persona
          : this.persona.valueOrNull,
      marketCode: this.marketCode.isUnchanged
          ? target.marketCode
          : this.marketCode.valueOrNull,
      currencyCode: this.currencyCode.isUnchanged
          ? target.currencyCode
          : this.currencyCode.valueOrNull,
      costSpentMinor: this.costSpentMinor.isUnchanged
          ? target.costSpentMinor
          : this.costSpentMinor.valueOrNull,
      costCapMinor: this.costCapMinor.isUnchanged
          ? target.costCapMinor
          : this.costCapMinor.valueOrNull,
      startedAt: this.startedAt.isUnchanged
          ? target.startedAt
          : this.startedAt.valueOrNull,
    );
  }

  @override
  AgentSessionPatch compose(ZorphyPatch<AgentSession> next) {
    if (next.isEmpty) return this;
    if (next is! AgentSessionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'AgentSessionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return AgentSessionPatch(
      agentSessionId: next.agentSessionId.isUnchanged
          ? this.agentSessionId
          : next.agentSessionId,
      persona: next.persona.isUnchanged ? this.persona : next.persona,
      marketCode: next.marketCode.isUnchanged
          ? this.marketCode
          : next.marketCode,
      currencyCode: next.currencyCode.isUnchanged
          ? this.currencyCode
          : next.currencyCode,
      costSpentMinor: next.costSpentMinor.isUnchanged
          ? this.costSpentMinor
          : next.costSpentMinor,
      costCapMinor: next.costCapMinor.isUnchanged
          ? this.costCapMinor
          : next.costCapMinor,
      startedAt: next.startedAt.isUnchanged ? this.startedAt : next.startedAt,
    );
  }

  @override
  AgentSessionPatch invert(AgentSession before) {
    return AgentSessionPatch(
      agentSessionId: this.agentSessionId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.agentSessionId),
      persona: this.persona.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.persona),
      marketCode: this.marketCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.marketCode),
      currencyCode: this.currencyCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.currencyCode),
      costSpentMinor: this.costSpentMinor.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.costSpentMinor),
      costCapMinor: this.costCapMinor.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.costCapMinor),
      startedAt: this.startedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.startedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.agentSessionId.isSet)
      wire['agentSessionId'] = this.agentSessionId.valueOrNull;
    if (this.persona.isSet) wire['persona'] = this.persona.valueOrNull;
    if (this.marketCode.isSet) wire['marketCode'] = this.marketCode.valueOrNull;
    if (this.currencyCode.isSet)
      wire['currencyCode'] = this.currencyCode.valueOrNull;
    if (this.costSpentMinor.isSet)
      wire['costSpentMinor'] = this.costSpentMinor.valueOrNull;
    if (this.costCapMinor.isSet)
      wire['costCapMinor'] = this.costCapMinor.valueOrNull;
    if (this.startedAt.isSet)
      wire['startedAt'] = this.startedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'AgentSession',
      'patchKind': 'AgentSession',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static AgentSessionPatch diff(AgentSession previous, AgentSession next) {
    if (identical(previous, next)) return AgentSessionPatch();
    final patch_agentSessionId = previous.agentSessionId != next.agentSessionId
        ? PatchValue<String>.set(next.agentSessionId)
        : const PatchValue<String>.unchanged();
    final patch_persona = previous.persona != next.persona
        ? PatchValue<String>.set(next.persona)
        : const PatchValue<String>.unchanged();
    final patch_marketCode = previous.marketCode != next.marketCode
        ? PatchValue<String>.set(next.marketCode)
        : const PatchValue<String>.unchanged();
    final patch_currencyCode = previous.currencyCode != next.currencyCode
        ? PatchValue<String>.set(next.currencyCode)
        : const PatchValue<String>.unchanged();
    final patch_costSpentMinor = previous.costSpentMinor != next.costSpentMinor
        ? PatchValue<int>.set(next.costSpentMinor)
        : const PatchValue<int>.unchanged();
    final patch_costCapMinor = previous.costCapMinor != next.costCapMinor
        ? PatchValue<int>.set(next.costCapMinor)
        : const PatchValue<int>.unchanged();
    final patch_startedAt = previous.startedAt != next.startedAt
        ? PatchValue<DateTime>.set(next.startedAt)
        : const PatchValue<DateTime>.unchanged();
    return AgentSessionPatch(
      agentSessionId: patch_agentSessionId,
      persona: patch_persona,
      marketCode: patch_marketCode,
      currencyCode: patch_currencyCode,
      costSpentMinor: patch_costSpentMinor,
      costCapMinor: patch_costCapMinor,
      startedAt: patch_startedAt,
    );
  }

  static ZorphyBoundaryResult<AgentSessionPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<String>? personaValue;
    if (ops != null && ops.containsKey('persona')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['persona'],
        '$prefix/persona',
        violations,
      );
      personaValue = (() {
        final personaDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/persona',
          violations,
        );
        return personaDecoded == null
            ? null
            : PatchValue<String>.set(personaDecoded);
      })();
    }
    PatchValue<String>? marketCodeValue;
    if (ops != null && ops.containsKey('marketCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['marketCode'],
        '$prefix/marketCode',
        violations,
      );
      marketCodeValue = (() {
        final marketCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/marketCode',
          violations,
        );
        return marketCodeDecoded == null
            ? null
            : PatchValue<String>.set(marketCodeDecoded);
      })();
    }
    PatchValue<String>? currencyCodeValue;
    if (ops != null && ops.containsKey('currencyCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['currencyCode'],
        '$prefix/currencyCode',
        violations,
      );
      currencyCodeValue = (() {
        final currencyCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/currencyCode',
          violations,
        );
        return currencyCodeDecoded == null
            ? null
            : PatchValue<String>.set(currencyCodeDecoded);
      })();
    }
    PatchValue<int>? costSpentMinorValue;
    if (ops != null && ops.containsKey('costSpentMinor')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['costSpentMinor'],
        '$prefix/costSpentMinor',
        violations,
      );
      costSpentMinorValue = (() {
        final costSpentMinorDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/costSpentMinor',
          violations,
        );
        return costSpentMinorDecoded == null
            ? null
            : PatchValue<int>.set(costSpentMinorDecoded);
      })();
    }
    PatchValue<int>? costCapMinorValue;
    if (ops != null && ops.containsKey('costCapMinor')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['costCapMinor'],
        '$prefix/costCapMinor',
        violations,
      );
      costCapMinorValue = (() {
        final costCapMinorDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/costCapMinor',
          violations,
        );
        return costCapMinorDecoded == null
            ? null
            : PatchValue<int>.set(costCapMinorDecoded);
      })();
    }
    PatchValue<DateTime>? startedAtValue;
    if (ops != null && ops.containsKey('startedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['startedAt'],
        '$prefix/startedAt',
        violations,
      );
      startedAtValue = (() {
        final startedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/startedAt',
          violations,
        );
        return startedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(startedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AgentSessionPatch>(
        targetType: 'AgentSessionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<AgentSessionPatch>(
      AgentSessionPatch(
        agentSessionId:
            agentSessionIdValue ?? const PatchValue<String>.unchanged(),
        persona: personaValue ?? const PatchValue<String>.unchanged(),
        marketCode: marketCodeValue ?? const PatchValue<String>.unchanged(),
        currencyCode: currencyCodeValue ?? const PatchValue<String>.unchanged(),
        costSpentMinor:
            costSpentMinorValue ?? const PatchValue<int>.unchanged(),
        costCapMinor: costCapMinorValue ?? const PatchValue<int>.unchanged(),
        startedAt: startedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class AgentSessionMockData {
  AgentSessionMockData._();

  static AgentSession single({int seed = 0, int depth = 0}) {
    return AgentSession.fromTrusted(
      agentSessionId: 'agentsessionid-${seed}',
      persona: 'persona-${seed}',
      marketCode: 'marketcode-${seed}',
      currencyCode: 'currencycode-${seed}',
      costSpentMinor: seed % 97 + 620,
      costCapMinor: seed % 97 + 344,
      startedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 420)),
    );
  }

  static AgentSession? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AgentSession> list({int count = 10}) {
    return List<AgentSession>.generate(count, (index) => single(seed: index));
  }

  static AgentSessionPatch samplePatch() {
    var patch = AgentSessionPatch();
    patch = patch.withAgentSessionId('agentsessionid-${0}');
    patch = patch.withPersona('persona-${0}');
    patch = patch.withMarketCode('marketcode-${0}');
    patch = patch.withCurrencyCode('currencycode-${0}');
    patch = patch.withCostSpentMinor(0 % 97 + 620);
    patch = patch.withCostCapMinor(0 % 97 + 344);
    patch = patch.withStartedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 420)),
    );
    return patch;
  }
}

class AgentSessionWireFixtures {
  AgentSessionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AgentSessionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('agentSessionId'));
    maps.add(Map<String, Object?>.of(base)..['agentSessionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('persona'));
    maps.add(Map<String, Object?>.of(base)..['persona'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('marketCode'));
    maps.add(Map<String, Object?>.of(base)..['marketCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('currencyCode'));
    maps.add(Map<String, Object?>.of(base)..['currencyCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('costSpentMinor'));
    maps.add(Map<String, Object?>.of(base)..['costSpentMinor'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('costCapMinor'));
    maps.add(Map<String, Object?>.of(base)..['costCapMinor'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('startedAt'));
    maps.add(Map<String, Object?>.of(base)..['startedAt'] = 'not-a-datetime');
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

/// Typed lenses over [AgentSession] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AgentSession.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AgentSessionLenses {
  const AgentSessionLenses();

  ZorphyLens<AgentSession, String> get agentSessionId =>
      const ZorphyLens<AgentSession, String>(
        path: AgentSession.agentSessionIdPointer,
        get: _getAgentSessionId,
        set: _setAgentSessionId,
      );

  static String _getAgentSessionId(AgentSession root) => root.agentSessionId;

  static AgentSession _setAgentSessionId(AgentSession root, String value) =>
      root.copyWith(agentSessionId: value);

  ZorphyLens<AgentSession, String> get persona =>
      const ZorphyLens<AgentSession, String>(
        path: AgentSession.personaPointer,
        get: _getPersona,
        set: _setPersona,
      );

  static String _getPersona(AgentSession root) => root.persona;

  static AgentSession _setPersona(AgentSession root, String value) =>
      root.copyWith(persona: value);

  ZorphyLens<AgentSession, String> get marketCode =>
      const ZorphyLens<AgentSession, String>(
        path: AgentSession.marketCodePointer,
        get: _getMarketCode,
        set: _setMarketCode,
      );

  static String _getMarketCode(AgentSession root) => root.marketCode;

  static AgentSession _setMarketCode(AgentSession root, String value) =>
      root.copyWith(marketCode: value);

  ZorphyLens<AgentSession, String> get currencyCode =>
      const ZorphyLens<AgentSession, String>(
        path: AgentSession.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static String _getCurrencyCode(AgentSession root) => root.currencyCode;

  static AgentSession _setCurrencyCode(AgentSession root, String value) =>
      root.copyWith(currencyCode: value);

  ZorphyLens<AgentSession, int> get costSpentMinor =>
      const ZorphyLens<AgentSession, int>(
        path: AgentSession.costSpentMinorPointer,
        get: _getCostSpentMinor,
        set: _setCostSpentMinor,
      );

  static int _getCostSpentMinor(AgentSession root) => root.costSpentMinor;

  static AgentSession _setCostSpentMinor(AgentSession root, int value) =>
      root.copyWith(costSpentMinor: value);

  ZorphyLens<AgentSession, int> get costCapMinor =>
      const ZorphyLens<AgentSession, int>(
        path: AgentSession.costCapMinorPointer,
        get: _getCostCapMinor,
        set: _setCostCapMinor,
      );

  static int _getCostCapMinor(AgentSession root) => root.costCapMinor;

  static AgentSession _setCostCapMinor(AgentSession root, int value) =>
      root.copyWith(costCapMinor: value);

  ZorphyLens<AgentSession, DateTime> get startedAt =>
      const ZorphyLens<AgentSession, DateTime>(
        path: AgentSession.startedAtPointer,
        get: _getStartedAt,
        set: _setStartedAt,
      );

  static DateTime _getStartedAt(AgentSession root) => root.startedAt;

  static AgentSession _setStartedAt(AgentSession root, DateTime value) =>
      root.copyWith(startedAt: value);
}

/// Typed field descriptors over [AgentSession] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AgentSessionFields.all`.
abstract final class AgentSessionFields {
  static const ZorphyField<AgentSession, String> agentSessionId =
      ZorphyField<AgentSession, String>(
        name: 'agentSessionId',
        jsonKey: 'agentSessionId',
        pointer: AgentSession.agentSessionIdPointer,
        get: _getAgentSessionId,
        set: _setAgentSessionId,
      );

  static const ZorphyField<AgentSession, String> persona =
      ZorphyField<AgentSession, String>(
        name: 'persona',
        jsonKey: 'persona',
        pointer: AgentSession.personaPointer,
        get: _getPersona,
        set: _setPersona,
      );

  static const ZorphyField<AgentSession, String> marketCode =
      ZorphyField<AgentSession, String>(
        name: 'marketCode',
        jsonKey: 'marketCode',
        pointer: AgentSession.marketCodePointer,
        get: _getMarketCode,
        set: _setMarketCode,
      );

  static const ZorphyField<AgentSession, String> currencyCode =
      ZorphyField<AgentSession, String>(
        name: 'currencyCode',
        jsonKey: 'currencyCode',
        pointer: AgentSession.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static const ZorphyField<AgentSession, int> costSpentMinor =
      ZorphyField<AgentSession, int>(
        name: 'costSpentMinor',
        jsonKey: 'costSpentMinor',
        pointer: AgentSession.costSpentMinorPointer,
        get: _getCostSpentMinor,
        set: _setCostSpentMinor,
      );

  static const ZorphyField<AgentSession, int> costCapMinor =
      ZorphyField<AgentSession, int>(
        name: 'costCapMinor',
        jsonKey: 'costCapMinor',
        pointer: AgentSession.costCapMinorPointer,
        get: _getCostCapMinor,
        set: _setCostCapMinor,
      );

  static const ZorphyField<AgentSession, DateTime> startedAt =
      ZorphyField<AgentSession, DateTime>(
        name: 'startedAt',
        jsonKey: 'startedAt',
        pointer: AgentSession.startedAtPointer,
        get: _getStartedAt,
        set: _setStartedAt,
      );

  static final List<ZorphyField<AgentSession, Object?>> all = List.unmodifiable(
    [
      agentSessionId.asObject,
      persona.asObject,
      marketCode.asObject,
      currencyCode.asObject,
      costSpentMinor.asObject,
      costCapMinor.asObject,
      startedAt.asObject,
    ],
  );

  static String _getAgentSessionId(AgentSession root) => root.agentSessionId;

  static AgentSession _setAgentSessionId(AgentSession root, String value) =>
      root.copyWith(agentSessionId: value);

  static String _getPersona(AgentSession root) => root.persona;

  static AgentSession _setPersona(AgentSession root, String value) =>
      root.copyWith(persona: value);

  static String _getMarketCode(AgentSession root) => root.marketCode;

  static AgentSession _setMarketCode(AgentSession root, String value) =>
      root.copyWith(marketCode: value);

  static String _getCurrencyCode(AgentSession root) => root.currencyCode;

  static AgentSession _setCurrencyCode(AgentSession root, String value) =>
      root.copyWith(currencyCode: value);

  static int _getCostSpentMinor(AgentSession root) => root.costSpentMinor;

  static AgentSession _setCostSpentMinor(AgentSession root, int value) =>
      root.copyWith(costSpentMinor: value);

  static int _getCostCapMinor(AgentSession root) => root.costCapMinor;

  static AgentSession _setCostCapMinor(AgentSession root, int value) =>
      root.copyWith(costCapMinor: value);

  static DateTime _getStartedAt(AgentSession root) => root.startedAt;

  static AgentSession _setStartedAt(AgentSession root, DateTime value) =>
      root.copyWith(startedAt: value);
}

/// The reflection-free descriptor for [AgentSession] (issue #251).
final class _AgentSessionDescriptor
    implements
        ZorphySingleKeyDescriptor<AgentSession>,
        ZorphyPatchWireDecodable<AgentSession>,
        ZorphyKeyMapDigestible<AgentSession>,
        ZorphySingleKeyDigestible<AgentSession> {
  const _AgentSessionDescriptor._();

  String get typeName {
    return 'AgentSession';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<AgentSession, Object?>> get principalKeyFields {
    return [
      Field<AgentSession, Object?>(
        'agentSessionId',
        (entity) => entity.agentSessionId,
        (entity, value) => entity.copyWith(agentSessionId: value as String),
      ),
    ];
  }

  Field<AgentSession, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(AgentSession entity) {
    return <String, Object?>{'agentSessionId': entity.agentSessionId};
  }

  ZorphyBoundaryResult<void> validateKey(AgentSession entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'AgentSession',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(AgentSession entity) {
    return _keySegment('agentSessionId', entity.agentSessionId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'agentSessionId', 'expected String');
    }
    return _keySegment('agentSessionId', key);
  }

  Object? keyComponent(AgentSession entity, String field) {
    switch (field) {
      case 'agentSessionId':
        return entity.agentSessionId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['agentSessionId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: AgentSession.agentSessionIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'AgentSession',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<AgentSession, Object?>> get fields {
    return [
      Field<AgentSession, Object?>(
        'agentSessionId',
        (entity) => entity.agentSessionId,
        (entity, value) => entity.copyWith(agentSessionId: value as String),
      ),
      Field<AgentSession, Object?>(
        'persona',
        (entity) => entity.persona,
        (entity, value) => entity.copyWith(persona: value as String),
      ),
      Field<AgentSession, Object?>(
        'marketCode',
        (entity) => entity.marketCode,
        (entity, value) => entity.copyWith(marketCode: value as String),
      ),
      Field<AgentSession, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) => entity.copyWith(currencyCode: value as String),
      ),
      Field<AgentSession, Object?>(
        'costSpentMinor',
        (entity) => entity.costSpentMinor,
        (entity, value) => entity.copyWith(costSpentMinor: value as int),
      ),
      Field<AgentSession, Object?>(
        'costCapMinor',
        (entity) => entity.costCapMinor,
        (entity, value) => entity.copyWith(costCapMinor: value as int),
      ),
      Field<AgentSession, Object?>(
        'startedAt',
        (entity) => entity.startedAt,
        (entity, value) => entity.copyWith(startedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<AgentSession>> get indexes {
    return const <ZorphyIndex<AgentSession>>[];
  }

  ZorphyPatch<AgentSession> diff(AgentSession previous, AgentSession next) {
    return AgentSessionPatch.diff(previous, next);
  }

  AgentSession applyPatch(
    AgentSession entity,
    ZorphyPatch<AgentSession> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(AgentSession entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AgentSession> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AgentSession.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<AgentSession>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return AgentSessionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<AgentSession>>>(
          (value) => BoundaryOk<ZorphyPatch<AgentSession>>(value),
          (error) => BoundaryErr<ZorphyPatch<AgentSession>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('agentSessionId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(AgentSession entity) {
    return entity.agentSessionId;
  }

  Field<AgentSession, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<AgentSession> a,
    ZorphyPatch<AgentSession> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<AgentSession> composePatches(
    ZorphyPatch<AgentSession> base,
    ZorphyPatch<AgentSession> next,
  ) {
    return base.compose(next);
  }
}
