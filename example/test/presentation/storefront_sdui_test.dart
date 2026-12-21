import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce_example/src/data/datasources/storefront_document_data_source.dart';
import 'package:zuraffa_commerce_example/src/presentation/storefront/storefront_document.dart';

/// The minimal presentation controller the renderer needs: the SDUI document
/// is static here, so no intent is ever dispatched.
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
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required UiScreenDocument document,
  required ZfaWidgetRegistry registry,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: UiScreenRenderer.fromDocument(
          document,
          controller: _PreviewController(),
          store: ZfaStore(
            registry: ZfaTypeRegistry(const <ZorphyEntityDescriptor>[]),
          ),
          registry: registry,
        ),
      ),
    ),
  );
  await tester.pump();
}

List<String> _renderedContractIds(WidgetTester tester) => tester
    .widgetList<ZfaContractMarker>(find.byType(ZfaContractMarker))
    .map((marker) => marker.contractId)
    .toList();

UiScreenDocument _home({
  String heroTitle = 'Summer sale',
  List<StorefrontSlot> extra = const <StorefrontSlot>[],
  int promoItems = 3,
}) {
  final document = buildStorefrontDocument(
    screenId: 'home',
    title: 'Storefront',
    slots: <StorefrontSlot>[
      StorefrontSlot('hero', params: <String, Object?>{'title': heroTitle}),
      const StorefrontSlot('flash-collection'),
      StorefrontSlot(
        'promo-grid',
        params: <String, Object?>{'itemCount': promoItems},
      ),
      ...extra,
    ],
  );
  expect(
    document.isOk,
    isTrue,
    reason: 'home slots are valid: ${document.errorOrNull}',
  );
  return document.valueOrNull!;
}

void main() {
  testWidgets('A1/U1/U5 one rendered node per slot with unique stable ids', (
    tester,
  ) async {
    final document = _home();
    await _pumpScreen(
      tester,
      document: document,
      registry: storefrontRegistry(),
    );

    expect(_renderedContractIds(tester), <String>[
      'home.root',
      'home.hero',
      'home.flash-collection',
      'home.promo-grid',
    ]);
    expect(duplicateContractIds(document.root), isEmpty);
    expect(find.text('Hero: Summer sale'), findsOneWidget);
  });

  testWidgets('A2 two renders of one document are identical', (tester) async {
    expect(_home(), _home(), reason: 'the AST has value equality');

    await _pumpScreen(
      tester,
      document: _home(),
      registry: storefrontRegistry(),
    );
    final first = _renderedContractIds(tester);
    await _pumpScreen(
      tester,
      document: _home(),
      registry: storefrontRegistry(),
    );

    expect(_renderedContractIds(tester), first);
  });

  testWidgets('A3/U2 an unknown slot degrades to the fallback', (tester) async {
    await _pumpScreen(
      tester,
      document: _home(extra: const <StorefrontSlot>[StorefrontSlot('mystery')]),
      registry: storefrontRegistry(),
    );

    expect(find.byType(ZfaUnknownSlot), findsOneWidget);
    expect(find.text('Hero: Summer sale'), findsOneWidget);
    expect(find.text('Flash: all'), findsOneWidget);
  });

  testWidgets('A4/U3 a 500-item promo grid builds only the visible window', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      document: _home(promoItems: 500),
      registry: storefrontRegistry(),
    );

    final built = find.textContaining('promo-').evaluate().length;
    expect(built, greaterThan(0));
    expect(
      built,
      lessThan(500),
      reason: 'ListView.builder materializes the window, not the catalog',
    );
  });

  testWidgets('U1 an edit to one slot leaves every contractId in place', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      document: _home(heroTitle: 'Before'),
      registry: storefrontRegistry(),
    );
    final before = _renderedContractIds(tester);

    await _pumpScreen(
      tester,
      document: _home(heroTitle: 'After'),
      registry: storefrontRegistry(),
    );

    expect(_renderedContractIds(tester), before);
    expect(find.text('Hero: After'), findsOneWidget);
  });

  test('U1 contractIdsOf walks slots and non-layout nodes', () {
    final document = _home();
    expect(contractIdsOf(document.root), <String>[
      'home.root',
      'home.hero',
      'home.flash-collection',
      'home.promo-grid',
    ]);

    final mixed = ZfaColumnNode.fromTrusted(
      contractId: 'home.mixed',
      children: <UiNode>[
        SlotUiNode.fromTrusted(contractId: 'home.slot', slotName: 'hero'),
        ZfaTextNode.fromTrusted(contractId: 'home.text', text: 'hi'),
        InteractiveUiNode.fromTrusted(contractId: 'home.button', enabled: true),
        CollectionUiNode.fromTrusted(
          contractId: 'home.list',
          items: <UiNode>[
            ZfaTextNode.fromTrusted(contractId: 'home.list.item', text: 'item'),
          ],
        ),
        AsyncBoundaryUiNode.fromTrusted(
          contractId: 'home.async',
          bind: '/state',
          contentNode: ZfaTextNode.fromTrusted(
            contractId: 'home.async.content',
            text: 'content',
          ),
        ),
      ],
    );
    final ids = contractIdsOf(mixed);
    expect(ids, <String>[
      'home.mixed',
      'home.slot',
      'home.text',
      'home.button',
      'home.list',
      'home.async',
    ], reason: 'depth-first, in document order');
    expect(
      ids,
      isNot(contains('home.list.item')),
      reason: 'a collection is a leaf: its items are not visited',
    );
    expect(
      ids,
      isNot(contains('home.async.content')),
      reason: 'an async boundary is a leaf: its content is not visited',
    );
  });

  test('a duplicate or root slot name is a typed boundary failure', () {
    Result<UiScreenDocument, AppFailure> build(List<StorefrontSlot> slots) =>
        buildStorefrontDocument(
          screenId: 'home',
          title: 'Storefront',
          slots: slots,
        );

    final duplicate = build(const <StorefrontSlot>[
      StorefrontSlot('hero'),
      StorefrontSlot('hero'),
    ]);
    expect(
      duplicate.isErr,
      isTrue,
      reason: 'duplicate names would collide their contractIds',
    );
    expect(
      duplicate.errorOrNull,
      isA<BoundaryViolationFailure>(),
      reason: 'the boundary answers a typed failure, never an ArgumentError',
    );

    final root = build(const <StorefrontSlot>[StorefrontSlot('root')]);
    expect(
      root.isErr,
      isTrue,
      reason: 'the root slot node is already home.root',
    );
    expect(root.errorOrNull, isA<BoundaryViolationFailure>());
  });

  test('U2 a repeated contractId is reported once', () {
    final root = ZfaColumnNode.fromTrusted(
      contractId: 'home.root',
      children: <UiNode>[
        ZfaTextNode.fromTrusted(contractId: 'home.repeat', text: 'a'),
        ZfaTextNode.fromTrusted(contractId: 'home.repeat', text: 'b'),
      ],
    );

    expect(duplicateContractIds(root), <String>['home.repeat']);
  });

  test('U4 contractIdsOf walks every node family depth-first', () {
    final root = ZfaColumnNode.fromTrusted(
      contractId: 'root',
      children: <UiNode>[
        ZfaTextNode.fromTrusted(contractId: 'text'),
        SlotUiNode.fromTrusted(contractId: 'slot', slotName: 'hero'),
        InteractiveUiNode.fromTrusted(contractId: 'button', enabled: true),
        CollectionUiNode.fromTrusted(contractId: 'list', items: <UiNode>[]),
        AsyncBoundaryUiNode.fromTrusted(
          contractId: 'async',
          bind: 'ui:/orders',
        ),
        ZfaColumnNode.fromTrusted(
          contractId: 'nested',
          children: <UiNode>[
            ZfaTextNode.fromTrusted(contractId: 'nested.text'),
          ],
        ),
      ],
    );

    expect(contractIdsOf(root), <String>[
      'root',
      'text',
      'slot',
      'button',
      'list',
      'async',
      'nested',
      'nested.text',
    ]);
  });
}
