import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/sync/wishlist_sync.dart';

/// A deterministic clock for the sync loop: no wall time, no real sleeps.
final class _TestClock implements ClockService {
  _TestClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  @override
  Future<void> sleep(Duration duration) async => _now = _now.add(duration);
}

/// The scriptable remote side of the wishlist sync loop.
final class _FakeWishlistRemote
    implements ZfaSyncTransport<StoreProduct, StoreProductKey> {
  final Map<StoreProductKey, StoreProduct> replica =
      <StoreProductKey, StoreProduct>{};
  final Map<StoreProductKey, ZorphyPatch<StoreProduct>> remoteDeltas =
      <StoreProductKey, ZorphyPatch<StoreProduct>>{};
  final List<Map<StoreProductKey, ZorphyPatch<StoreProduct>>> pushes =
      <Map<StoreProductKey, ZorphyPatch<StoreProduct>>>[];

  /// The idempotency keys the server has stored a result for.
  final Map<String, int> appliedByKey = <String, int>{};

  /// How many batches the server actually applied (a replay is not one).
  int applyCount = 0;

  /// The last patch the server applied per key.
  final Map<StoreProductKey, ZorphyPatch<StoreProduct>> applied =
      <StoreProductKey, ZorphyPatch<StoreProduct>>{};

  /// When true, the batch is applied and then the call throws, the crash shape
  /// between the server's commit and the client's retire.
  bool crashAfterApply = false;

  @override
  Future<Result<ZfaSyncPull<StoreProduct, StoreProductKey>, AppFailure>>
  remotePatches({String? cursor}) async =>
      Ok<ZfaSyncPull<StoreProduct, StoreProductKey>, AppFailure>(
        ZfaSyncPull<StoreProduct, StoreProductKey>(
          patches: Map<StoreProductKey, ZorphyPatch<StoreProduct>>.of(
            remoteDeltas,
          ),
          cursor: cursor ?? 'base-0',
        ),
      );

  @override
  Future<Result<void, AppFailure>> push(
    Map<StoreProductKey, ZorphyPatch<StoreProduct>> patches, {
    required String idempotencyKey,
  }) async {
    pushes.add(Map<StoreProductKey, ZorphyPatch<StoreProduct>>.of(patches));
    if (!appliedByKey.containsKey(idempotencyKey)) {
      appliedByKey[idempotencyKey] = applyCount++;
      patches.forEach((key, patch) {
        applied[key] = patch;
        final base = replica[key];
        if (base != null) replica[key] = patch.apply(base);
      });
      if (crashAfterApply) {
        throw StateError('simulated crash after the remote applied the batch');
      }
    }
    return Ok<void, AppFailure>(null);
  }
}

StoreProduct _product({bool wishlisted = false}) => StoreProduct.fromTrusted(
  sellerId: 'arrrrny',
  sku: 'SKU-1',
  handle: 'trail-shoe',
  title: 'Trail Shoe',
  brand: 'Zuraffa',
  category: 'shoes',
  isWishlisted: wishlisted,
);

void main() {
  late _TestClock clock;
  late _FakeWishlistRemote remote;
  late InMemoryOutboxStorage storage;
  late WishlistSyncService service;
  final StoreProduct product = _product();
  final StoreProductKey key = product.principalKey;

  WishlistSyncService build() =>
      WishlistSyncService(clock: clock, remote: remote, storage: storage);

  setUp(() {
    clock = _TestClock(DateTime.utc(2026, 12, 20, 12));
    remote = _FakeWishlistRemote()..replica[key] = product;
    storage = InMemoryOutboxStorage();
    service = build();
  });

  test(
    'A9/U14 an offline toggle updates the store and queues the write',
    () async {
      await service.toggle(product, ZfaContext.root());

      expect(
        (await storage.readPending()).single.requestId,
        'wishlist-${key.sellerId}-${key.sku}',
      );
      expect(service.local[key]?.isWishlisted, isTrue);
      expect(await service.pendingCount, 1);
      expect(remote.pushes, isEmpty, reason: 'offline: nothing drained yet');
    },
  );

  test(
    'A10/U15 reconnect drains the queued write once and empties the outbox',
    () async {
      await service.toggle(product, ZfaContext.root());

      final report = await service.drain(ZfaContext.root());

      expect(report.valueOrNull, isNotNull);
      expect(remote.pushes, hasLength(1));
      expect(remote.applyCount, 1);
      expect(remote.replica[key]?.isWishlisted, isTrue);
      expect(await service.pendingCount, 0);
      // The per-key request id is the batch's idempotency identity: the key
      // the server stored the result under must carry it verbatim.
      expect(
        remote.appliedByKey.keys.single,
        contains('wishlist-arrrrny-SKU-1'),
      );
    },
  );

  test(
    'A11/U16 a conflict merges local-wins and stores the merged value',
    () async {
      remote.remoteDeltas[key] = StoreProductPatch(
        isWishlisted: const PatchValue<bool>.set(false),
      );
      await service.toggle(
        product,
        ZfaContext.root(),
      ); // local: wishlisted -> true

      final report = await service.drain(ZfaContext.root());

      expect(report.valueOrNull, isNotNull);
      expect(
        remote.applied[key]?.toWire()['isWishlisted'],
        isTrue,
        reason: 'the merge applies remote then local, so local wins',
      );
      expect(remote.replica[key]?.isWishlisted, isTrue);
    },
  );

  test('A12/U18 a crash mid-drain applies nothing twice', () async {
    await service.toggle(product, ZfaContext.root());
    remote.crashAfterApply = true;

    final crashed = await service.drain(ZfaContext.root());
    expect(crashed.errorOrNull, isNotNull);
    expect(remote.applyCount, 1);

    // The process restarts over the same durable storage and the same remote.
    remote.crashAfterApply = false;
    final restarted = build();
    final replayed = await restarted.drain(ZfaContext.root());

    expect(replayed.valueOrNull, isNotNull);
    expect(
      remote.applyCount,
      1,
      reason:
          'the replay re-sends the same idempotency key; the stored '
          'result answers it instead of applying the batch twice',
    );
    expect(await restarted.pendingCount, 0);
  });

  test('U17 a write for a deleted entity settles as a typed skip', () async {
    await service.toggle(product, ZfaContext.root());
    service.markDeleted(key, ZfaContext.root());

    final first = await service.drain(ZfaContext.root());

    expect(first.valueOrNull?.skipped, <StoreProductKey>[key]);
    expect(remote.pushes, isEmpty);
    expect(await service.pendingCount, 0);

    // Not a retry storm: the next drain has nothing left for that entity.
    await service.drain(ZfaContext.root());
    expect(remote.pushes, isEmpty);
  });

  test('U17 a re-wishlisted key syncs once its tombstone settled', () async {
    await service.toggle(product, ZfaContext.root());
    service.markDeleted(key, ZfaContext.root());
    await service.drain(ZfaContext.root());
    expect(remote.pushes, isEmpty);

    // The tombstone settled the writes queued before the delete; this is a
    // new write and must reach the remote.
    await service.toggle(product, ZfaContext.root());
    final second = await service.drain(ZfaContext.root());

    expect(second.valueOrNull?.skipped, isEmpty);
    expect(remote.pushes, hasLength(1));
    expect(remote.pushes.single.keys, contains(key));
    expect(remote.replica[key]?.isWishlisted, isTrue);
  });

  test('U17 the default outbox storage is in-memory', () async {
    final defaulted = WishlistSyncService(clock: clock, remote: remote);
    await defaulted.toggle(product, ZfaContext.root());

    expect(await defaulted.pendingCount, 1);
    expect((await defaulted.drain(ZfaContext.root())).valueOrNull, isNotNull);
  });

  test('U17 dispose releases the worker', () async {
    await service.toggle(product, ZfaContext.root());
    service.dispose(ZfaContext.root());

    expect(await service.pendingCount, 1, reason: 'dispose keeps the queue');
  });

  test('U17 a malformed queued key is a typed drain failure', () async {
    await storage.enqueue(
      ZfaOutboxEntry(
        entryId: 'malformed-1',
        entityType: 'StoreProduct',
        entityKeyWire: <String, Object?>{'sellerId': 1, 'sku': null},
        requestId: 'wishlist-malformed',
        patchWire: const <String, Object?>{},
        createdAtMillis: 0,
      ),
    );
    service.markDeleted(key, ZfaContext.root());

    final report = await service.drain(ZfaContext.root());

    final failure = report.errorOrNull;
    expect(failure, isA<BoundaryViolationFailure>());
    expect(
      (failure as BoundaryViolationFailure).violations.map((v) => v.path),
      <String>['/sellerId', '/sku'],
    );
  });

  test(
    'U19 a service without storage defaults to the in-memory outbox',
    () async {
      final bare = WishlistSyncService(clock: clock, remote: remote);

      await bare.toggle(product, ZfaContext.root());
      expect(await bare.pendingCount, 1);

      bare.dispose(ZfaContext.root());
    },
  );

  test('U20 a malformed key wire fails the drain as a typed error', () async {
    await storage.enqueue(
      ZfaOutboxEntry.fromTrusted(
        entryId: 'corrupt-1',
        entityType: 'StoreProduct',
        entityKeyWire: <String, Object?>{'sellerId': 42, 'sku': 42},
        requestId: 'req-corrupt-1',
        patchWire: StoreProductPatch(
          isWishlisted: const PatchValue<bool>.set(true),
        ).toWire(),
        createdAtMillis: clock.now().millisecondsSinceEpoch,
      ),
    );
    service.markDeleted(key, ZfaContext.root());

    final report = await service.drain(ZfaContext.root());

    final failure = report.errorOrNull;
    expect(failure, isA<BoundaryViolationFailure>());
    expect(
      (failure! as BoundaryViolationFailure).violations.map(
        (violation) => violation.path,
      ),
      <String>['/sellerId', '/sku'],
    );
  });
}
