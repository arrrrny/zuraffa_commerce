import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;
import 'package:zuraffa_commerce/ui.dart';

import 'src/data/datasources/store_cart_data_source.dart';
import 'src/data/datasources/store_checkout_session_data_source.dart';
import 'src/data/datasources/store_collection_data_source.dart';
import 'src/data/datasources/store_promotion_rule_data_source.dart';
import 'src/domain/domain.dart';
import 'src/domain/usecases/apply_promo.dart';
import 'src/domain/usecases/add_to_cart.dart';
import 'src/domain/usecases/begin_checkout.dart';
import 'src/domain/usecases/browse_collection.dart';
import 'src/domain/usecases/complete_order.dart';
import 'src/app/commerce_tab_shell.dart';
import 'src/infrastructure/vendure/fake_catalog.dart';

export 'src/app/commerce_tab_shell.dart';
export 'src/presentation/pdp/product_detail_screen.dart';

const String _defaultDatabasePath = 'zuraffa_durable.db';

/// The application composition root.
class ZuraffaCommerceExampleApp extends StatefulWidget {
  const ZuraffaCommerceExampleApp({super.key, this.persistence});

  /// Overrides the boot persistence. Null (default) boots the real file-backed
  /// sqlite durable storage. Tests running in the fake-async zone pass an
  /// in-memory descriptor — the file bootstrap cannot complete there.
  final ZfaPersistenceDescriptor? persistence;

  /// Boots the application root on the real sqlite durable storage and
  /// registers the commerce use cases. Use [bootWith] to inject the storage
  /// (path or an open sqlite connection) for pure-Dart tests.
  static Future<Result<ZuraffaBootstrap, AppFailure>> boot() =>
      bootWith(persistence: const SqlitePersistenceDescriptor());

  static Future<Result<ZuraffaBootstrap, AppFailure>> bootWith({
    ZfaPersistenceDescriptor persistence = const SqlitePersistenceDescriptor(),
    String sqliteDatabasePath = _defaultDatabasePath,
    sqlite3.Database? sqliteDatabase,
  }) async {
    final booted = await ZuraffaBootstrap.run(
      descriptors: const <ZorphyEntityDescriptor>[
        Cart.descriptor,
        CheckoutSession.descriptor,
        Collection.descriptor,
        PromotionRule.descriptor,
      ],
      modules: <ZfaModule>[
        ZuraffaCommerceBundle(config: ZuraffaCommerceConfig()),
      ],
      persistence: persistence,
      sqliteDatabasePath: sqliteDatabasePath,
      sqliteDatabase: sqliteDatabase,
    );
    final bootstrap = booted.valueOrNull;
    if (bootstrap != null) {
      _registerCommerceUseCases(bootstrap);
    }
    return booted;
  }

  /// Registers the commerce domain use cases on [bootstrap]'s supervisor,
  /// each backed by its store data source over the booted container store.
  static void _registerCommerceUseCases(ZuraffaBootstrap bootstrap) {
    final store = bootstrap.container.requireStore();
    final collectionAdapter = InMemoryZfaStore<Collection>(
      store: store,
      descriptor: Collection.descriptor,
    );
    final cartAdapter = InMemoryZfaStore<Cart>(
      store: store,
      descriptor: Cart.descriptor,
    );
    final checkoutAdapter = InMemoryZfaStore<CheckoutSession>(
      store: store,
      descriptor: CheckoutSession.descriptor,
    );
    final promotionAdapter = InMemoryZfaStore<PromotionRule>(
      store: store,
      descriptor: PromotionRule.descriptor,
    );
    bootstrap.container
      ..registerStoreAdapter(collectionAdapter)
      ..registerStoreAdapter(cartAdapter)
      ..registerStoreAdapter(checkoutAdapter)
      ..registerStoreAdapter(promotionAdapter);

    bootstrap.registerUseCase<BrowseCollectionIntent, Collection>(
      intentName: 'browse_collection_intent',
      decodeIntent: (wire) =>
          BrowseCollectionIntent.fromWire(wire).getOrThrow(),
      useCase: BrowseCollectionUseCase(
        StoreCollectionDataSource(collectionAdapter),
      ),
    );
    bootstrap.registerUseCase<BeginCheckoutIntent, Cart>(
      intentName: 'begin_checkout_intent',
      decodeIntent: (wire) => BeginCheckoutIntent.fromWire(wire).getOrThrow(),
      useCase: BeginCheckoutUseCase(StoreCartDataSource(cartAdapter)),
    );
    bootstrap.registerUseCase<CompleteOrderIntent, CheckoutSession>(
      intentName: 'complete_order_intent',
      decodeIntent: (wire) => CompleteOrderIntent.fromWire(wire).getOrThrow(),
      useCase: CompleteOrderUseCase(
        StoreCheckoutSessionDataSource(checkoutAdapter),
      ),
    );
    bootstrap.registerUseCase<ApplyPromoIntent, PromotionRule>(
      intentName: 'apply_promo_intent',
      decodeIntent: (wire) => ApplyPromoIntent.fromWire(wire).getOrThrow(),
      useCase: ApplyPromoUseCase(
        StorePromotionRuleDataSource(promotionAdapter),
      ),
    );
    final addToCartUseCase = AddToCartUseCase(StoreCartDataSource(cartAdapter));
    bootstrap.container.register<AddToCartUseCase>(addToCartUseCase);
    bootstrap.registerUseCase<AddToCartIntent, Cart>(
      intentName: 'add_to_cart_intent',
      decodeIntent: (wire) => AddToCartIntent.fromWire(wire).getOrThrow(),
      useCase: addToCartUseCase,
    );
  }

  @override
  State<ZuraffaCommerceExampleApp> createState() =>
      _ZuraffaCommerceExampleAppState();
}

class _ZuraffaCommerceExampleAppState extends State<ZuraffaCommerceExampleApp> {
  ZfaMarketContext _market = FakeCatalog.marketContexts().first;

  @override
  Widget build(BuildContext context) {
    final boot = widget.persistence == null
        ? ZuraffaCommerceExampleApp.boot
        : () => ZuraffaCommerceExampleApp.bootWith(
            persistence: widget.persistence!,
          );
    return ZuraffaAppRunner(
      bootstrap: boot,
      builder: (context, bootstrap) => ZfaMarketScope(
        market: _market,
        child: Directionality(
          textDirection: _market.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: CommerceTabShell(
            bootstrap: bootstrap,
            onMarketChanged: (market) => setState(() => _market = market),
          ),
        ),
      ),
    );
  }
}
