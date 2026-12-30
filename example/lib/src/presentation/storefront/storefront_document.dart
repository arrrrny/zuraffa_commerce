import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_ui/dynamic_ui.dart';
// Pinned deep import: no public barrel in zuraffa_ui re-exports this overlay
// (only zfa_xray_* is re-exported via dynamic_ui.dart); revisit when upstream
// exports it from a barrel.
// ignore: implementation_imports
import 'package:zuraffa_ui/src/devtools/zfa_contract_inspector_overlay.dart';
import 'package:zuraffa_ui/zfa.dart';

/// The storefront's native slot allowlist over the engine's default registry.
///
/// `promo-grid` is a lazy [ListView] on purpose: a 500-item grid must build
/// only its visible window.
ZfaWidgetRegistry storefrontRegistry() {
  final registry = ZfaWidgetRegistry.defaultRegistry();
  registry
    ..registerSlot(
      'hero',
      (context, node) => Padding(
        padding: const EdgeInsets.all(12),
        child: Text('Hero: ${node.stringParam('title') ?? 'storefront'}'),
      ),
    )
    ..registerSlot(
      'flash-collection',
      (context, node) => Padding(
        padding: const EdgeInsets.all(12),
        child: Text('Flash: ${node.stringParam('collection') ?? 'all'}'),
      ),
    )
    ..registerSlot(
      'promo-grid',
      (context, node) => SizedBox(
        height: 320,
        child: ListView.builder(
          itemCount: node.intParam('itemCount') ?? 0,
          itemBuilder: (context, index) =>
              ListTile(dense: true, title: Text('promo-$index')),
        ),
      ),
    );
  return registry;
}

/// Every `contractId` in [root], depth-first, in document order.
List<String> contractIdsOf(UiNode root) {
  final ids = <String>[];
  void visit(UiNode node) {
    ids.add(node.contractId);
    switch (node) {
      case LayoutUiNode(:final children):
        children.forEach(visit);
      case SlotUiNode():
      case DisplayUiNode():
      case InteractiveUiNode():
      case CollectionUiNode():
      case AsyncBoundaryUiNode():
        break;
    }
  }

  visit(root);
  return List<String>.unmodifiable(ids);
}

/// The `contractId`s repeated in [root], in first-repeat order.
List<String> duplicateContractIds(UiNode root) {
  final seen = <String>{};
  final duplicates = <String>[];
  for (final id in contractIdsOf(root)) {
    if (!seen.add(id) && !duplicates.contains(id)) duplicates.add(id);
  }
  return List<String>.unmodifiable(duplicates);
}

/// Renders [document] through the storefront allowlist inside the contract
/// inspector overlay: debug builds get the inspect toggle and the details
/// panel over the rendered tree, release builds const-fold the overlay away.
Widget storefrontDocumentView({
  required UiScreenDocument document,
  required ZfaController<Object, ZorphyIntentBase, Object> controller,
  required ZfaStore store,
  ZfaWidgetRegistry? registry,
}) => ZfaContractInspectorOverlay(
  root: document.root,
  child: UiScreenRenderer.fromDocument(
    document,
    controller: controller,
    store: store,
    registry: registry ?? storefrontRegistry(),
  ),
);
