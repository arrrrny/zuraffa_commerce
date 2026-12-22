import 'package:zuraffa_commerce/commerce.dart';

import '../../domain/domain.dart';

/// The principal key of a wishlisted product (composite: seller + sku).
typedef WishlistKey = StoreProductKey;

/// What one wishlist drain did: the patches pushed, the keys skipped because
/// their entity was deleted, and the conflicts the merge reported.
final class WishlistDrainReport {
  const WishlistDrainReport({
    required this.pushed,
    required this.skipped,
    required this.conflicts,
  });

  /// The merged patches the remote accepted, keyed by entity.
  final Map<WishlistKey, ZorphyPatch<StoreProduct>> pushed;

  /// Keys whose queued write was retired without a push: the entity is gone,
  /// so replaying the write can never succeed.
  final List<WishlistKey> skipped;

  /// Keys that diverged under a non-local-wins strategy.
  final List<ZfaSyncConflict<StoreProduct, WishlistKey>> conflicts;
}

/// Offline-first wishlist sync over the fleet's durable outbox.
///
/// A toggle commits to [local] first, then queues the patch in a
/// [ZfaSyncOutbox] backed by [ZfaOutboxStorage] (in-memory by default). The
/// drain runs through [ZfaSyncWorker]: it pulls the remote deltas, three-way
/// merges them with [ZfaConflictStrategy.localWins], pushes the merged batch
/// under a stable idempotency key and retires it only after the push was
/// accepted. A crash between the push and the retire replays the same batch
/// under the same key, so the remote applies it once.
///
/// A queued write for an entity [markDeleted] tombstoned is retired as a typed
/// skip before the drain: it is reported in
/// [WishlistDrainReport.skipped] and never retried.
final class WishlistSyncService {
  WishlistSyncService({
    required this._clock,
    required this._remote,
    ZfaOutboxStorage? storage,
  }) : _storage = storage ?? InMemoryOutboxStorage() {
    _outbox = ZfaSyncOutbox<StoreProduct, WishlistKey>(
      storage: _storage,
      codec: _codec,
      conflictStrategy: ZfaConflictStrategy.localWins,
      createdAtMillis: () => _clock.now().millisecondsSinceEpoch,
    );
    _worker = ZfaSyncWorker<StoreProduct, WishlistKey>(
      outbox: _outbox,
      clock: _clock,
      transport: _remote,
      policy: const ZfaSyncDrainPolicy.manual(),
    );
  }

  static const ZfaOutboxCodec<StoreProduct, WishlistKey> _codec =
      _WishlistOutboxCodec();

  final ClockService _clock;
  final ZfaSyncTransport<StoreProduct, WishlistKey> _remote;
  final ZfaOutboxStorage _storage;
  late final ZfaSyncOutbox<StoreProduct, WishlistKey> _outbox;
  late final ZfaSyncWorker<StoreProduct, WishlistKey> _worker;

  /// The local replica the UI reads: a toggle lands here before its outbox
  /// entry exists, so an offline edit is visible immediately.
  final Map<WishlistKey, StoreProduct> local = <WishlistKey, StoreProduct>{};

  final Set<WishlistKey> _deleted = <WishlistKey>{};

  /// The writes waiting for a drain.
  Future<int> get pendingCount => _outbox.pendingCount;

  /// Flips the wishlist flag locally, then queues the patch.
  Future<Result<void, AppFailure>> toggle(
    StoreProduct product,
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    final WishlistKey key = product.principalKey;
    final current = local[key] ?? product;
    final next = current.copyWith(isWishlisted: !current.isWishlisted);
    local[key] = next;
    await _outbox.enqueue(
      key,
      StoreProductPatch(isWishlisted: PatchValue<bool>.set(next.isWishlisted)),
      requestId: 'wishlist-${key.sellerId}-${key.sku}',
      context: context,
    );
    return const Ok<void, AppFailure>(null);
  }

  /// Tombstones [key]: its local row and every queued write for it are settled
  /// as a skip on the next drain.
  Result<void, AppFailure> markDeleted(WishlistKey key, ZfaContext context) {
    context.throwIfCancelled();
    local.remove(key);
    _deleted.add(key);
    return const Ok<void, AppFailure>(null);
  }

  /// Drains the queue once: settle tombstones, then pull-merge-push-retire.
  Future<Result<WishlistDrainReport, AppFailure>> drain(
    ZfaContext context,
  ) async {
    context.throwIfCancelled();
    final skipped = <WishlistKey>[];
    // A snapshot: a key tombstoned mid-drain keeps its tombstone for the next
    // drain instead of being cleared by this one.
    final tombstones = <WishlistKey>{..._deleted};
    if (tombstones.isNotEmpty) {
      final purge = await _outbox.resolve(
        const <WishlistKey, ZorphyPatch<StoreProduct>>{},
        context: context,
      );
      switch (purge) {
        case Err<ZfaOutboxDrain<StoreProduct, WishlistKey>, AppFailure>(
          :final failure,
        ):
          return Err<WishlistDrainReport, AppFailure>(failure);
        case Ok<ZfaOutboxDrain<StoreProduct, WishlistKey>, AppFailure>(
          :final value,
        ):
          final entries = <ZfaOutboxEntry>[];
          for (final entry in value.entries) {
            final key = _codec.decodeKey(entry.entityKeyWire).valueOrNull;
            if (key != null && tombstones.contains(key)) {
              entries.add(entry);
              skipped.add(key);
            }
          }
          if (entries.isNotEmpty) {
            await _outbox.retire(
              ZfaOutboxDrain<StoreProduct, WishlistKey>(
                patches: const <WishlistKey, ZorphyPatch<StoreProduct>>{},
                entries: entries,
              ),
            );
          }
          // The tombstone settled the writes queued before the delete; a
          // later toggle for the same key is a new write and must sync.
          _deleted.removeAll(tombstones);
      }
    }
    context.throwIfCancelled();
    final tick = await _worker.tick();
    switch (tick) {
      case Err<ZfaSyncTick<StoreProduct, WishlistKey>, AppFailure>(
        :final failure,
      ):
        return Err<WishlistDrainReport, AppFailure>(failure);
      case Ok<ZfaSyncTick<StoreProduct, WishlistKey>, AppFailure>(:final value):
        return Ok<WishlistDrainReport, AppFailure>(
          WishlistDrainReport(
            pushed: value.pushed,
            skipped: skipped,
            conflicts: value.conflicts,
          ),
        );
    }
  }

  /// Releases the worker's subscriptions.
  ///
  /// [context] is accepted for the boundary shape but never consulted:
  /// cleanup must run even on a done context, so there is no cancellation
  /// seam to honour.
  Result<void, AppFailure> dispose(ZfaContext context) {
    _worker.dispose();
    return const Ok<void, AppFailure>(null);
  }
}

/// The wishlist key codec: the entity's composite principal key is a record,
/// which the kernel's canonical key encoder does not accept, so it is encoded
/// field by field here and decoded back into the typed record.
final class _WishlistOutboxCodec
    implements ZfaOutboxCodec<StoreProduct, WishlistKey> {
  const _WishlistOutboxCodec();

  @override
  Map<String, Object?> encodeKey(WishlistKey key) => <String, Object?>{
    'sellerId': key.sellerId,
    'sku': key.sku,
  };

  @override
  Map<String, Object?> encodePatch(ZorphyPatch<StoreProduct> patch) =>
      patch.toWire();

  @override
  ZorphyBoundaryResult<WishlistKey> decodeKey(Map<String, Object?> wire) {
    final sellerId = wire['sellerId'];
    final sku = wire['sku'];
    if (sellerId is String && sku is String) {
      return BoundaryOk<WishlistKey>((sellerId: sellerId, sku: sku));
    }
    return BoundaryErr<WishlistKey>(
      targetType: 'StoreProductKey',
      violations: <FieldViolation>[
        if (sellerId is! String)
          FieldViolation(
            path: '/sellerId',
            expected: 'String',
            actual: '$sellerId',
          ),
        if (sku is! String)
          FieldViolation(path: '/sku', expected: 'String', actual: '$sku'),
      ],
    );
  }

  @override
  ZorphyBoundaryResult<ZorphyPatch<StoreProduct>> decodePatch(
    Map<String, Object?> wire,
  ) => StoreProductPatch.fromWire(wire);
}
