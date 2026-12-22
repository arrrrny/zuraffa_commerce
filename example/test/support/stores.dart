import 'package:zuraffa_commerce/commerce.dart';

/// Shared store fixtures for the example tests.
ZfaStore registryStore(List<ZorphyEntityDescriptor> descriptors) =>
    ZfaStore(registry: ZfaTypeRegistry(descriptors));

/// An in-memory adapter over [store]'s bucket for [descriptor]'s type.
InMemoryZfaStore<T> adapterOn<T extends ZorphyEntityBase<Object?>>(
  ZfaStore store,
  ZorphyEntityDescriptor<T> descriptor,
) => InMemoryZfaStore<T>(store: store, descriptor: descriptor);

/// Delegates to [inner] except for the operations named by the `fail*` flags,
/// which answer [failure]. Drives the views' typed-failure branches. A [gate]
/// holds `upsert` open until it completes, so a test can land a second call
/// while the first is still in flight.
final class FailingStore<T extends ZorphyEntityBase<Object?>>
    implements ZfaStoreAdapter<T> {
  FailingStore(
    this.inner, {
    this.failUpsert = false,
    this.failReadAll = false,
    this.failDelete = false,
    this.gate,
    AppFailure? failure,
  }) : failure =
           failure ??
           AppFailure.storage(message: 'disk full', code: 'test.diskFull');

  final ZfaStoreAdapter<T> inner;
  final bool failUpsert;
  final bool failReadAll;
  final bool failDelete;
  final Future<void>? gate;
  final AppFailure failure;

  @override
  ZorphyEntityDescriptor<T> get descriptor => inner.descriptor;

  @override
  Future<Result<T?, AppFailure>> read(Object key) => inner.read(key);

  @override
  Future<Result<List<T>, AppFailure>> readAll() async =>
      failReadAll ? Err(failure) : inner.readAll();

  @override
  Future<Result<T, AppFailure>> decode(
    Map<String, Object?> raw, {
    ZfaComputePool? computePool,
  }) => inner.decode(raw, computePool: computePool);

  @override
  Future<Result<T, AppFailure>> upsert(T entity) async {
    if (gate != null) await gate;
    return failUpsert ? Err(failure) : inner.upsert(entity);
  }

  @override
  Future<Result<T, AppFailure>> patch(Object key, ZorphyPatch<T> patch) =>
      inner.patch(key, patch);

  @override
  Future<Result<T?, AppFailure>> compareAndSet(
    Object key,
    bool Function(T? current) predicate,
    T Function(T? current) next,
  ) => inner.compareAndSet(key, predicate, next);

  @override
  Future<Result<bool, AppFailure>> delete(Object key) async =>
      failDelete ? Err(failure) : inner.delete(key);

  @override
  Future<Result<ZfaStoreMutation, AppFailure>> batch(
    void Function(ZfaStoreBatch batch) mutations,
  ) => inner.batch(mutations);

  @override
  ZfaQuery<T> query({ZorphyFilter<T>? where}) => inner.query(where: where);

  @override
  Stream<List<T>> watch({ZorphyFilter<T>? where}) => inner.watch(where: where);

  @override
  Stream<List<T>> watchQuery(
    ZfaQuery<T> query, {
    Duration debounce = Duration.zero,
  }) => inner.watchQuery(query, debounce: debounce);

  @override
  Future<Result<List<T>, AppFailure>> load() => inner.load();

  @override
  Future<void> dispose() => inner.dispose();
}
