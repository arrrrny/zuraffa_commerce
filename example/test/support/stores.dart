import 'package:zuraffa_commerce/commerce.dart';

/// Shared store fixtures for the example tests.
ZfaStore registryStore(List<ZorphyEntityDescriptor> descriptors) =>
    ZfaStore(registry: ZfaTypeRegistry(descriptors));

/// An in-memory adapter over [store]'s bucket for [descriptor]'s type.
InMemoryZfaStore<T> adapterOn<T extends ZorphyEntityBase<Object?>>(
  ZfaStore store,
  ZorphyEntityDescriptor<T> descriptor,
) => InMemoryZfaStore<T>(store: store, descriptor: descriptor);
