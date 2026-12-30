import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_ui/zfa.dart';

import '../../domain/domain.dart';
import '../../infrastructure/vendure/fake_catalog.dart';
import '../pdp/async_slice_view.dart';
import '../storefront/storefront_document.dart';

/// The Home tab body: the storefront as an SDUI document rendered through the
/// native slot allowlist inside the contract inspector overlay, with collection
/// chips filtering the catalog and a wishlist over the product grid.
///
/// The catalog arrives as a future (the shell re-creates it when the scenario
/// changes); this view owns the [AsyncSlice] that [AsyncSliceView] renders, the
/// collection filter and the wishlist. Adding to cart and opening the product
/// detail are callbacks into the shell.
class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.catalogFuture,
    required this.priceFor,
    required this.onAdd,
    required this.onOpenProduct,
  });

  /// The catalog to render; a new future re-runs the slice (scenario change).
  final Future<Result<List<StoreProduct>, AppFailure>> catalogFuture;

  /// Market-aware price formatting for a product.
  final String Function(StoreProduct product) priceFor;

  /// Adds a product to the cart (the shell's cart session).
  final void Function(StoreProduct product) onAdd;

  /// Opens the product detail route for [product].
  final void Function(StoreProduct product) onOpenProduct;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final HomeController _controller = HomeController();
  late final ZfaStore _store = ZfaStore(
    registry: ZfaTypeRegistry(const <ZorphyEntityDescriptor>[]),
  );
  AsyncSlice<List<StoreProduct>> _slice = AsyncSliceLoading();
  String? _collection;
  final Set<String> _wishlist = <String>{};

  @override
  void initState() {
    super.initState();
    _run(widget.catalogFuture);
  }

  @override
  void didUpdateWidget(covariant HomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.catalogFuture, widget.catalogFuture)) {
      _run(widget.catalogFuture);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<Result<List<StoreProduct>, AppFailure>> future,
  ) async {
    setState(() => _slice = AsyncSliceLoading());
    try {
      final result = await future;
      if (!mounted) return;
      setState(() {
        _slice = switch (result) {
          Ok<List<StoreProduct>, AppFailure>(:final value) =>
            AsyncSliceReady<List<StoreProduct>>(data: value),
          Err<List<StoreProduct>, AppFailure>(:final failure) =>
            AsyncSliceFailed<List<StoreProduct>>(
              failure: failure,
              staleData: null,
            ),
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _slice = AsyncSliceFailed<List<StoreProduct>>(
          failure: AppFailure.unexpected(message: 'Catalog load failed'),
          staleData: null,
        );
      });
    }
  }

  List<StoreProduct> _visible(List<StoreProduct> products) {
    final selected = _collection;
    if (selected == null) return products;
    final keys = FakeCatalog.collections()
        .firstWhere((collection) => collection.collectionId == selected)
        .productKeys;
    return products
        .where((product) => keys.contains('${product.sellerId}/${product.sku}'))
        .toList();
  }

  void _toggleWishlist(StoreProduct product) {
    final key = '${product.sellerId}/${product.sku}';
    setState(() {
      if (!_wishlist.remove(key)) _wishlist.add(key);
    });
  }

  UiScreenDocument _document(int itemCount) => UiScreenDocument.fromTrusted(
    screenId: 'home',
    title: 'Storefront',
    schemaVersion: 1,
    root: ZfaColumnNode.fromTrusted(
      contractId: 'home.root',
      children: <UiNode>[
        SlotUiNode.fromTrusted(
          contractId: 'home.product-grid',
          slotName: 'product-grid',
          slotParams: <String, Object?>{'itemCount': itemCount},
        ),
      ],
    ),
    initialLocalParams: const <String, Object?>{},
  );

  Widget _grid(List<StoreProduct> products) {
    if (products.isEmpty) {
      return const Center(child: Text('No products in this scenario'));
    }
    final registry = ZfaWidgetRegistry.defaultRegistry()
      ..registerSlot(
        'product-grid',
        (context, node) => _productTiles(products),
      );
    return storefrontDocumentView(
      document: _document(products.length),
      controller: _controller,
      store: _store,
      registry: registry,
    );
  }

  Widget _productTiles(List<StoreProduct> products) {
    if (products.isEmpty) {
      return const Center(child: Text('No products in this scenario'));
    }
    // Non-scrollable: the document root is a column and the renderer wraps slot
    // content in a Semantics widget, so a scrollable here would be unbounded or
    // non-flexible. The Home-level ListView (see build) does the scrolling.
    return Column(
      children: <Widget>[
        for (final product in products)
          ListTile(
            key: ValueKey<String>('product-${product.sku}'),
            title: Text(product.title),
            subtitle: Text('${product.brand} · ${widget.priceFor(product)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  icon: Icon(
                    _wishlist.contains('${product.sellerId}/${product.sku}')
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                  onPressed: () => _toggleWishlist(product),
                ),
                IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () => widget.onAdd(product),
                ),
              ],
            ),
            onTap: () => widget.onOpenProduct(product),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AsyncSliceView<List<StoreProduct>>(
      slice: _slice,
      onIdle: const SizedBox.shrink(),
      onLoading: const Center(child: CircularProgressIndicator()),
      onFailed: (failure, stale) => Center(child: Text(failure.message)),
      onReady: (products) => Column(
        children: <Widget>[
          Wrap(
            spacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: const Text('All'),
                selected: _collection == null,
                onSelected: (_) => setState(() => _collection = null),
              ),
              for (final collection in FakeCatalog.collections())
                ChoiceChip(
                  label: Text(collection.title),
                  selected: _collection == collection.collectionId,
                  onSelected: (_) =>
                      setState(() => _collection = collection.collectionId),
                ),
            ],
          ),
          Expanded(
            child: ListView(children: <Widget>[_grid(_visible(products))]),
          ),
        ],
      ),
    );
  }
}

/// The controller the storefront renderer is bound to. The grid uses plain
/// buttons, so dispatch is a pass-through; it exists because
/// [UiScreenRenderer.fromDocument] requires a controller.
final class HomeController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  final ZfaSignal<Object> _state = ZfaSignal<Object>(Object(), Object());

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => Ok(null);

  @override
  void dispose() {}
}
