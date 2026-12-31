// dart format width=80
part of 'checkout_session.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CheckoutSession
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const CheckoutSession.fromTrusted({
    required this.checkoutId,
    required this.cartId,
    required this.step,
    required this.idempotencyKey,
    this.paymentRef,
  });

  final String checkoutId;

  final String cartId;

  final String step;

  final String idempotencyKey;

  final String? paymentRef;

  static const CheckoutSessionLenses lenses = CheckoutSessionLenses();

  static const ZorphySingleKeyDescriptor<CheckoutSession> descriptor =
      _CheckoutSessionDescriptor._();

  static const String checkoutIdPointer = '/checkoutId';

  static const String cartIdPointer = '/cartId';

  static const String stepPointer = '/step';

  static const String idempotencyKeyPointer = '/idempotencyKey';

  static const String paymentRefPointer = '/paymentRef';

  CheckoutSessionCopyWith get copyWith => _CheckoutSessionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CheckoutSession &&
        this.checkoutId == other.checkoutId &&
        this.cartId == other.cartId &&
        this.step == other.step &&
        this.idempotencyKey == other.idempotencyKey &&
        this.paymentRef == other.paymentRef;
  }

  @override
  int get hashCode =>
      Object.hashAll([checkoutId, cartId, step, idempotencyKey, paymentRef]);

  @override
  String toString() =>
      'CheckoutSession(checkoutId: ${checkoutId}, cartId: ${cartId}, step: ${step}, idempotencyKey: ${idempotencyKey}, paymentRef: ${paymentRef})';

  String get principalKey => checkoutId;

  static ZorphyBoundaryResult<CheckoutSession> fromWire(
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
      return BoundaryErr<CheckoutSession>(
        targetType: 'CheckoutSession',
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
          'checkoutId',
          'cartId',
          'step',
          'idempotencyKey',
          'paymentRef',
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
    final Object? raw_checkoutId = rawMap['checkoutId'];
    final String? _checkoutId = _boundaryAs<String>(
      raw_checkoutId,
      checkoutIdPointer,
      violations,
    );
    final Object? raw_cartId = rawMap['cartId'];
    final String? _cartId = _boundaryAs<String>(
      raw_cartId,
      cartIdPointer,
      violations,
    );
    final Object? raw_step = rawMap['step'];
    final String? _step = _boundaryAs<String>(
      raw_step,
      stepPointer,
      violations,
    );
    final Object? raw_idempotencyKey = rawMap['idempotencyKey'];
    final String? _idempotencyKey = _boundaryAs<String>(
      raw_idempotencyKey,
      idempotencyKeyPointer,
      violations,
    );
    final Object? raw_paymentRef = rawMap['paymentRef'];
    String? _paymentRef;
    if (raw_paymentRef != null) {
      _paymentRef = _boundaryAs<String>(
        raw_paymentRef,
        paymentRefPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CheckoutSession>(
        targetType: 'CheckoutSession',
        violations: violations,
      );
    }
    return BoundaryOk<CheckoutSession>(
      CheckoutSession.fromTrusted(
        checkoutId: _checkoutId!,
        cartId: _cartId!,
        step: _step!,
        idempotencyKey: _idempotencyKey!,
        paymentRef: _paymentRef,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CheckoutSession',
      );
    }
    final map = <String, Object?>{};
    map['checkoutId'] = this.checkoutId;
    map['cartId'] = this.cartId;
    map['step'] = this.step;
    map['idempotencyKey'] = this.idempotencyKey;
    final _paymentRef = this.paymentRef;
    if (_paymentRef != null) {
      map['paymentRef'] = _paymentRef;
    }
    return map;
  }

  static ZorphyBoundaryResult<CheckoutSession> fromJson(
    Map<String, dynamic> json,
  ) {
    return CheckoutSession.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CheckoutSession].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CheckoutSession, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      checkoutIdPointer => ZorphyLens<CheckoutSession, Object?>(
        path: checkoutIdPointer,
        get: (root) => root.checkoutId,
        set: (root, value) => root.copyWith(checkoutId: value as String),
      ),
      cartIdPointer => ZorphyLens<CheckoutSession, Object?>(
        path: cartIdPointer,
        get: (root) => root.cartId,
        set: (root, value) => root.copyWith(cartId: value as String),
      ),
      stepPointer => ZorphyLens<CheckoutSession, Object?>(
        path: stepPointer,
        get: (root) => root.step,
        set: (root, value) => root.copyWith(step: value as String),
      ),
      idempotencyKeyPointer => ZorphyLens<CheckoutSession, Object?>(
        path: idempotencyKeyPointer,
        get: (root) => root.idempotencyKey,
        set: (root, value) => root.copyWith(idempotencyKey: value as String),
      ),
      paymentRefPointer => ZorphyLens<CheckoutSession, Object?>(
        path: paymentRefPointer,
        get: (root) => root.paymentRef,
        set: (root, value) => root.copyWith(paymentRef: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CheckoutSessionCopyWith {
  CheckoutSession call({
    String? checkoutId,
    String? cartId,
    String? step,
    String? idempotencyKey,
    Object? paymentRef = _sentinel,
  });
}

final class _CheckoutSessionCopyWith implements CheckoutSessionCopyWith {
  const _CheckoutSessionCopyWith(this._value);

  final CheckoutSession _value;

  @override
  CheckoutSession call({
    Object? checkoutId,
    Object? cartId,
    Object? step,
    Object? idempotencyKey,
    Object? paymentRef = _sentinel,
  }) {
    _value;
    return CheckoutSession.fromTrusted(
      checkoutId: checkoutId == null ? _value.checkoutId : checkoutId as String,
      cartId: cartId == null ? _value.cartId : cartId as String,
      step: step == null ? _value.step : step as String,
      idempotencyKey: idempotencyKey == null
          ? _value.idempotencyKey
          : idempotencyKey as String,
      paymentRef: _zorphyCopyWithIdentical(paymentRef, _sentinel)
          ? _value.paymentRef
          : paymentRef as String?,
    );
  }
}

final class CheckoutSessionPatch implements ZorphyPatch<CheckoutSession> {
  CheckoutSessionPatch({
    PatchValue<String> checkoutId = const PatchValue.unchanged(),
    PatchValue<String> cartId = const PatchValue.unchanged(),
    PatchValue<String> step = const PatchValue.unchanged(),
    PatchValue<String> idempotencyKey = const PatchValue.unchanged(),
    PatchValue<String?> paymentRef = const PatchValue.unchanged(),
  }) : checkoutId = checkoutId,
       cartId = cartId,
       step = step,
       idempotencyKey = idempotencyKey,
       paymentRef = paymentRef;

  final PatchValue<String> checkoutId;

  final PatchValue<String> cartId;

  final PatchValue<String> step;

  final PatchValue<String> idempotencyKey;

  final PatchValue<String?> paymentRef;

  CheckoutSessionPatch withCheckoutId(String value) {
    return CheckoutSessionPatch(
      checkoutId: PatchValue.set(value),
      cartId: this.cartId,
      step: this.step,
      idempotencyKey: this.idempotencyKey,
      paymentRef: this.paymentRef,
    );
  }

  CheckoutSessionPatch withCartId(String value) {
    return CheckoutSessionPatch(
      checkoutId: this.checkoutId,
      cartId: PatchValue.set(value),
      step: this.step,
      idempotencyKey: this.idempotencyKey,
      paymentRef: this.paymentRef,
    );
  }

  CheckoutSessionPatch withStep(String value) {
    return CheckoutSessionPatch(
      checkoutId: this.checkoutId,
      cartId: this.cartId,
      step: PatchValue.set(value),
      idempotencyKey: this.idempotencyKey,
      paymentRef: this.paymentRef,
    );
  }

  CheckoutSessionPatch withIdempotencyKey(String value) {
    return CheckoutSessionPatch(
      checkoutId: this.checkoutId,
      cartId: this.cartId,
      step: this.step,
      idempotencyKey: PatchValue.set(value),
      paymentRef: this.paymentRef,
    );
  }

  CheckoutSessionPatch withPaymentRef(String? value) {
    return CheckoutSessionPatch(
      checkoutId: this.checkoutId,
      cartId: this.cartId,
      step: this.step,
      idempotencyKey: this.idempotencyKey,
      paymentRef: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return checkoutId.isUnchanged &&
        cartId.isUnchanged &&
        step.isUnchanged &&
        idempotencyKey.isUnchanged &&
        paymentRef.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.checkoutId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CheckoutSession.checkoutIdPointer
            : '${CheckoutSession.checkoutIdPointer}$pointer',
      );
    }
    for (final pointer in this.cartId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CheckoutSession.cartIdPointer
            : '${CheckoutSession.cartIdPointer}$pointer',
      );
    }
    for (final pointer in this.step.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CheckoutSession.stepPointer
            : '${CheckoutSession.stepPointer}$pointer',
      );
    }
    for (final pointer in this.idempotencyKey.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CheckoutSession.idempotencyKeyPointer
            : '${CheckoutSession.idempotencyKeyPointer}$pointer',
      );
    }
    for (final pointer in this.paymentRef.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CheckoutSession.paymentRefPointer
            : '${CheckoutSession.paymentRefPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CheckoutSession apply(covariant CheckoutSession target) {
    if (isEmpty) return target;
    return target.copyWith(
      checkoutId: this.checkoutId.isUnchanged
          ? target.checkoutId
          : this.checkoutId.valueOrNull,
      cartId: this.cartId.isUnchanged ? target.cartId : this.cartId.valueOrNull,
      step: this.step.isUnchanged ? target.step : this.step.valueOrNull,
      idempotencyKey: this.idempotencyKey.isUnchanged
          ? target.idempotencyKey
          : this.idempotencyKey.valueOrNull,
      paymentRef: this.paymentRef.isUnchanged
          ? target.paymentRef
          : this.paymentRef.valueOrNull,
    );
  }

  @override
  CheckoutSessionPatch compose(ZorphyPatch<CheckoutSession> next) {
    if (next.isEmpty) return this;
    if (next is! CheckoutSessionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CheckoutSessionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CheckoutSessionPatch(
      checkoutId: next.checkoutId.isUnchanged
          ? this.checkoutId
          : next.checkoutId,
      cartId: next.cartId.isUnchanged ? this.cartId : next.cartId,
      step: next.step.isUnchanged ? this.step : next.step,
      idempotencyKey: next.idempotencyKey.isUnchanged
          ? this.idempotencyKey
          : next.idempotencyKey,
      paymentRef: next.paymentRef.isUnchanged
          ? this.paymentRef
          : next.paymentRef,
    );
  }

  @override
  CheckoutSessionPatch invert(CheckoutSession before) {
    return CheckoutSessionPatch(
      checkoutId: this.checkoutId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.checkoutId),
      cartId: this.cartId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.cartId),
      step: this.step.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.step),
      idempotencyKey: this.idempotencyKey.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.idempotencyKey),
      paymentRef: this.paymentRef.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.paymentRef),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.checkoutId.isSet) wire['checkoutId'] = this.checkoutId.valueOrNull;
    if (this.cartId.isSet) wire['cartId'] = this.cartId.valueOrNull;
    if (this.step.isSet) wire['step'] = this.step.valueOrNull;
    if (this.idempotencyKey.isSet)
      wire['idempotencyKey'] = this.idempotencyKey.valueOrNull;
    if (this.paymentRef.isSet) wire['paymentRef'] = this.paymentRef.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CheckoutSession',
      'patchKind': 'CheckoutSession',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CheckoutSessionPatch diff(
    CheckoutSession previous,
    CheckoutSession next,
  ) {
    if (identical(previous, next)) return CheckoutSessionPatch();
    final patch_checkoutId = previous.checkoutId != next.checkoutId
        ? PatchValue<String>.set(next.checkoutId)
        : const PatchValue<String>.unchanged();
    final patch_cartId = previous.cartId != next.cartId
        ? PatchValue<String>.set(next.cartId)
        : const PatchValue<String>.unchanged();
    final patch_step = previous.step != next.step
        ? PatchValue<String>.set(next.step)
        : const PatchValue<String>.unchanged();
    final patch_idempotencyKey = previous.idempotencyKey != next.idempotencyKey
        ? PatchValue<String>.set(next.idempotencyKey)
        : const PatchValue<String>.unchanged();
    final patch_paymentRef = previous.paymentRef != next.paymentRef
        ? PatchValue<String?>.set(next.paymentRef)
        : const PatchValue<String?>.unchanged();
    return CheckoutSessionPatch(
      checkoutId: patch_checkoutId,
      cartId: patch_cartId,
      step: patch_step,
      idempotencyKey: patch_idempotencyKey,
      paymentRef: patch_paymentRef,
    );
  }

  static ZorphyBoundaryResult<CheckoutSessionPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? checkoutIdValue;
    if (ops != null && ops.containsKey('checkoutId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['checkoutId'],
        '$prefix/checkoutId',
        violations,
      );
      checkoutIdValue = (() {
        final checkoutIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/checkoutId',
          violations,
        );
        return checkoutIdDecoded == null
            ? null
            : PatchValue<String>.set(checkoutIdDecoded);
      })();
    }
    PatchValue<String>? cartIdValue;
    if (ops != null && ops.containsKey('cartId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['cartId'],
        '$prefix/cartId',
        violations,
      );
      cartIdValue = (() {
        final cartIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/cartId',
          violations,
        );
        return cartIdDecoded == null
            ? null
            : PatchValue<String>.set(cartIdDecoded);
      })();
    }
    PatchValue<String>? stepValue;
    if (ops != null && ops.containsKey('step')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['step'],
        '$prefix/step',
        violations,
      );
      stepValue = (() {
        final stepDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/step',
          violations,
        );
        return stepDecoded == null ? null : PatchValue<String>.set(stepDecoded);
      })();
    }
    PatchValue<String>? idempotencyKeyValue;
    if (ops != null && ops.containsKey('idempotencyKey')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['idempotencyKey'],
        '$prefix/idempotencyKey',
        violations,
      );
      idempotencyKeyValue = (() {
        final idempotencyKeyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/idempotencyKey',
          violations,
        );
        return idempotencyKeyDecoded == null
            ? null
            : PatchValue<String>.set(idempotencyKeyDecoded);
      })();
    }
    PatchValue<String?>? paymentRefValue;
    if (ops != null && ops.containsKey('paymentRef')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['paymentRef'],
        '$prefix/paymentRef',
        violations,
      );
      paymentRefValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final paymentRefDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/paymentRef',
          violations,
        );
        return paymentRefDecoded == null
            ? null
            : PatchValue<String?>.set(paymentRefDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CheckoutSessionPatch>(
        targetType: 'CheckoutSessionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CheckoutSessionPatch>(
      CheckoutSessionPatch(
        checkoutId: checkoutIdValue ?? const PatchValue<String>.unchanged(),
        cartId: cartIdValue ?? const PatchValue<String>.unchanged(),
        step: stepValue ?? const PatchValue<String>.unchanged(),
        idempotencyKey:
            idempotencyKeyValue ?? const PatchValue<String>.unchanged(),
        paymentRef: paymentRefValue ?? const PatchValue<String?>.unchanged(),
      ),
    );
  }
}

class CheckoutSessionMockData {
  CheckoutSessionMockData._();

  static CheckoutSession single({int seed = 0, int depth = 0}) {
    return CheckoutSession.fromTrusted(
      checkoutId: 'checkoutid-${seed}',
      cartId: 'cartid-${seed}',
      step: 'step-${seed}',
      idempotencyKey: 'idempotencykey-${seed}',
      paymentRef: 'paymentref-${seed}',
    );
  }

  static CheckoutSession? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CheckoutSession> list({int count = 10}) {
    return List<CheckoutSession>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static CheckoutSessionPatch samplePatch() {
    var patch = CheckoutSessionPatch();
    patch = patch.withCheckoutId('checkoutid-${0}');
    patch = patch.withCartId('cartid-${0}');
    patch = patch.withStep('step-${0}');
    patch = patch.withIdempotencyKey('idempotencykey-${0}');
    patch = patch.withPaymentRef('paymentref-${0}');
    return patch;
  }
}

class CheckoutSessionWireFixtures {
  CheckoutSessionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CheckoutSessionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('checkoutId'));
    maps.add(Map<String, Object?>.of(base)..['checkoutId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('cartId'));
    maps.add(Map<String, Object?>.of(base)..['cartId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('step'));
    maps.add(Map<String, Object?>.of(base)..['step'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('idempotencyKey'));
    maps.add(Map<String, Object?>.of(base)..['idempotencyKey'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['paymentRef'] = 12345);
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

/// Typed lenses over [CheckoutSession] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CheckoutSession.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CheckoutSessionLenses {
  const CheckoutSessionLenses();

  ZorphyLens<CheckoutSession, String> get checkoutId =>
      const ZorphyLens<CheckoutSession, String>(
        path: CheckoutSession.checkoutIdPointer,
        get: _getCheckoutId,
        set: _setCheckoutId,
      );

  static String _getCheckoutId(CheckoutSession root) => root.checkoutId;

  static CheckoutSession _setCheckoutId(CheckoutSession root, String value) =>
      root.copyWith(checkoutId: value);

  ZorphyLens<CheckoutSession, String> get cartId =>
      const ZorphyLens<CheckoutSession, String>(
        path: CheckoutSession.cartIdPointer,
        get: _getCartId,
        set: _setCartId,
      );

  static String _getCartId(CheckoutSession root) => root.cartId;

  static CheckoutSession _setCartId(CheckoutSession root, String value) =>
      root.copyWith(cartId: value);

  ZorphyLens<CheckoutSession, String> get step =>
      const ZorphyLens<CheckoutSession, String>(
        path: CheckoutSession.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static String _getStep(CheckoutSession root) => root.step;

  static CheckoutSession _setStep(CheckoutSession root, String value) =>
      root.copyWith(step: value);

  ZorphyLens<CheckoutSession, String> get idempotencyKey =>
      const ZorphyLens<CheckoutSession, String>(
        path: CheckoutSession.idempotencyKeyPointer,
        get: _getIdempotencyKey,
        set: _setIdempotencyKey,
      );

  static String _getIdempotencyKey(CheckoutSession root) => root.idempotencyKey;

  static CheckoutSession _setIdempotencyKey(
    CheckoutSession root,
    String value,
  ) => root.copyWith(idempotencyKey: value);

  ZorphyLens<CheckoutSession, String?> get paymentRef =>
      const ZorphyLens<CheckoutSession, String?>(
        path: CheckoutSession.paymentRefPointer,
        get: _getPaymentRef,
        set: _setPaymentRef,
      );

  static String? _getPaymentRef(CheckoutSession root) => root.paymentRef;

  static CheckoutSession _setPaymentRef(CheckoutSession root, String? value) =>
      root.copyWith(paymentRef: value);
}

/// Typed field descriptors over [CheckoutSession] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CheckoutSessionFields.all`.
abstract final class CheckoutSessionFields {
  static const ZorphyField<CheckoutSession, String> checkoutId =
      ZorphyField<CheckoutSession, String>(
        name: 'checkoutId',
        jsonKey: 'checkoutId',
        pointer: CheckoutSession.checkoutIdPointer,
        get: _getCheckoutId,
        set: _setCheckoutId,
      );

  static const ZorphyField<CheckoutSession, String> cartId =
      ZorphyField<CheckoutSession, String>(
        name: 'cartId',
        jsonKey: 'cartId',
        pointer: CheckoutSession.cartIdPointer,
        get: _getCartId,
        set: _setCartId,
      );

  static const ZorphyField<CheckoutSession, String> step =
      ZorphyField<CheckoutSession, String>(
        name: 'step',
        jsonKey: 'step',
        pointer: CheckoutSession.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static const ZorphyField<CheckoutSession, String> idempotencyKey =
      ZorphyField<CheckoutSession, String>(
        name: 'idempotencyKey',
        jsonKey: 'idempotencyKey',
        pointer: CheckoutSession.idempotencyKeyPointer,
        get: _getIdempotencyKey,
        set: _setIdempotencyKey,
      );

  static const ZorphyField<CheckoutSession, String?> paymentRef =
      ZorphyField<CheckoutSession, String?>(
        name: 'paymentRef',
        jsonKey: 'paymentRef',
        pointer: CheckoutSession.paymentRefPointer,
        get: _getPaymentRef,
        set: _setPaymentRef,
      );

  static final List<ZorphyField<CheckoutSession, Object?>> all =
      List.unmodifiable([
        checkoutId.asObject,
        cartId.asObject,
        step.asObject,
        idempotencyKey.asObject,
        paymentRef.asObject,
      ]);

  static String _getCheckoutId(CheckoutSession root) => root.checkoutId;

  static CheckoutSession _setCheckoutId(CheckoutSession root, String value) =>
      root.copyWith(checkoutId: value);

  static String _getCartId(CheckoutSession root) => root.cartId;

  static CheckoutSession _setCartId(CheckoutSession root, String value) =>
      root.copyWith(cartId: value);

  static String _getStep(CheckoutSession root) => root.step;

  static CheckoutSession _setStep(CheckoutSession root, String value) =>
      root.copyWith(step: value);

  static String _getIdempotencyKey(CheckoutSession root) => root.idempotencyKey;

  static CheckoutSession _setIdempotencyKey(
    CheckoutSession root,
    String value,
  ) => root.copyWith(idempotencyKey: value);

  static String? _getPaymentRef(CheckoutSession root) => root.paymentRef;

  static CheckoutSession _setPaymentRef(CheckoutSession root, String? value) =>
      root.copyWith(paymentRef: value);
}

/// The reflection-free descriptor for [CheckoutSession] (issue #251).
final class _CheckoutSessionDescriptor
    implements
        ZorphySingleKeyDescriptor<CheckoutSession>,
        ZorphyPatchWireDecodable<CheckoutSession>,
        ZorphyKeyMapDigestible<CheckoutSession>,
        ZorphySingleKeyDigestible<CheckoutSession> {
  const _CheckoutSessionDescriptor._();

  String get typeName {
    return 'CheckoutSession';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<CheckoutSession, Object?>> get principalKeyFields {
    return [
      Field<CheckoutSession, Object?>(
        'checkoutId',
        (entity) => entity.checkoutId,
        (entity, value) => entity.copyWith(checkoutId: value as String),
      ),
    ];
  }

  Field<CheckoutSession, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(CheckoutSession entity) {
    return <String, Object?>{'checkoutId': entity.checkoutId};
  }

  ZorphyBoundaryResult<void> validateKey(CheckoutSession entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CheckoutSession',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CheckoutSession entity) {
    return _keySegment('checkoutId', entity.checkoutId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'checkoutId', 'expected String');
    }
    return _keySegment('checkoutId', key);
  }

  Object? keyComponent(CheckoutSession entity, String field) {
    switch (field) {
      case 'checkoutId':
        return entity.checkoutId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['checkoutId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: CheckoutSession.checkoutIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CheckoutSession',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<CheckoutSession, Object?>> get fields {
    return [
      Field<CheckoutSession, Object?>(
        'checkoutId',
        (entity) => entity.checkoutId,
        (entity, value) => entity.copyWith(checkoutId: value as String),
      ),
      Field<CheckoutSession, Object?>(
        'cartId',
        (entity) => entity.cartId,
        (entity, value) => entity.copyWith(cartId: value as String),
      ),
      Field<CheckoutSession, Object?>(
        'step',
        (entity) => entity.step,
        (entity, value) => entity.copyWith(step: value as String),
      ),
      Field<CheckoutSession, Object?>(
        'idempotencyKey',
        (entity) => entity.idempotencyKey,
        (entity, value) => entity.copyWith(idempotencyKey: value as String),
      ),
      Field<CheckoutSession, Object?>(
        'paymentRef',
        (entity) => entity.paymentRef,
        (entity, value) => entity.copyWith(paymentRef: value as String?),
      ),
    ];
  }

  List<ZorphyIndex<CheckoutSession>> get indexes {
    return const <ZorphyIndex<CheckoutSession>>[];
  }

  ZorphyPatch<CheckoutSession> diff(
    CheckoutSession previous,
    CheckoutSession next,
  ) {
    return CheckoutSessionPatch.diff(previous, next);
  }

  CheckoutSession applyPatch(
    CheckoutSession entity,
    ZorphyPatch<CheckoutSession> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CheckoutSession entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CheckoutSession> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CheckoutSession.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CheckoutSession>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CheckoutSessionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CheckoutSession>>>(
          (value) => BoundaryOk<ZorphyPatch<CheckoutSession>>(value),
          (error) => BoundaryErr<ZorphyPatch<CheckoutSession>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('checkoutId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(CheckoutSession entity) {
    return entity.checkoutId;
  }

  Field<CheckoutSession, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CheckoutSession> a,
    ZorphyPatch<CheckoutSession> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<CheckoutSession> composePatches(
    ZorphyPatch<CheckoutSession> base,
    ZorphyPatch<CheckoutSession> next,
  ) {
    return base.compose(next);
  }
}
