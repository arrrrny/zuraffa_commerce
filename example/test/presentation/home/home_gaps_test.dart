import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/app/zuraffa_commerce_example.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/presentation/home/home_view.dart';
import 'package:zuraffa_commerce_example/src/presentation/storefront/storefront_document.dart';
import 'package:zuraffa_ui/zfa.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

String _price(StoreProduct product) => product.sku;

Future<Result<List<StoreProduct>, AppFailure>> _okCatalog() async =>
    Ok(const <StoreProduct>[]);

void main() {
  testWidgets('a throwing catalog future shows the failed slice', (
    tester,
  ) async {
    // Drive the error through a Completer completed after mount: a pre-completed
    // Future.error is reported to the test framework as unhandled even though the
    // view catches it, so the error is delivered once the slice is listening.
    final catalog = Completer<Result<List<StoreProduct>, AppFailure>>();
    await tester.pumpWidget(
      _host(
        HomeView(
          catalogFuture: catalog.future,
          priceFor: _price,
          onAdd: (_) {},
          onOpenProduct: (_) {},
        ),
      ),
    );
    await tester.pump(); // loading slice
    catalog.completeError(StateError('boom'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // The catch branch installs AsyncSliceFailed; the view must not crash.
    expect(tester.takeException(), isNull);
    expect(find.text('Catalog load failed'), findsOneWidget);
  });

  testWidgets('rebuilding with a new catalog future re-runs the slice', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        HomeView(
          catalogFuture: _okCatalog(),
          priceFor: _price,
          onAdd: (_) {},
          onOpenProduct: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Rebuild with a different future: didUpdateWidget re-runs the slice.
    await tester.pumpWidget(
      _host(
        HomeView(
          catalogFuture: Future<Result<List<StoreProduct>, AppFailure>>.value(
            Ok(const <StoreProduct>[]),
          ),
          priceFor: _price,
          onAdd: (_) {},
          onOpenProduct: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('HomeController dispatches through as a pass-through', () async {
    final controller = HomeController();
    addTearDown(controller.dispose);
    expect(controller.state, isNotNull);
    final result = await controller.dispatch(
      ToggleWishlistIntent(productKey: 'k'),
      ZfaContext.root(),
    );
    expect(result.isOk, isTrue);
  });

  testWidgets('storefrontDocumentView defaults the registry when omitted', (
    tester,
  ) async {
    final document = UiScreenDocument.fromTrusted(
      screenId: 'gap-screen',
      title: 'Gap',
      schemaVersion: 1,
      root: ZfaColumnNode.fromTrusted(
        contractId: 'gap.root',
        children: <UiNode>[
          SlotUiNode.fromTrusted(
            contractId: 'gap.slot',
            slotName: 's',
            slotParams: const <String, Object?>{},
          ),
        ],
      ),
      initialLocalParams: const <String, Object?>{},
    );
    final controller = _PreviewController();
    await tester.pumpWidget(
      _host(
        storefrontDocumentView(
          document: document,
          controller: controller,
          store: ZfaStore(
            registry: ZfaTypeRegistry(const <ZorphyEntityDescriptor>[]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('routeAt returns null for an unknown path', () {
    expect(routeAt('/definitely/not/a/route'), isNull);
  });
}

/// A minimal presentation controller the renderer accepts.
final class _PreviewController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _PreviewController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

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
