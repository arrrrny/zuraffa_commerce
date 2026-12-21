import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

/// One server-declared storefront slot.
final class StorefrontSlot {
  const StorefrontSlot(this.name, {this.params});

  /// The slot id the native allowlist resolves.
  final String name;

  /// The typed params the slot builder reads.
  final Map<String, Object?>? params;
}

/// Builds the storefront screen from the server's slot list.
///
/// Every slot becomes one [SlotUiNode] whose `contractId` is derived from its
/// path (`<screenId>.<slot>`), so identity is stable across reorder-free edits
/// and never comes from the wire payload. The root is a [ZfaColumnNode].
UiScreenDocument buildStorefrontDocument({
  required String screenId,
  required String title,
  required List<StorefrontSlot> slots,
}) {
  final names = <String>{};
  for (final slot in slots) {
    if (slot.name == 'root' || !names.add(slot.name)) {
      throw ArgumentError.value(
        slot.name,
        'slots',
        'storefront slot names must be unique and must not be "root"',
      );
    }
  }
  return UiScreenDocument.fromTrusted(
    screenId: screenId,
    title: title,
    schemaVersion: 1,
    root: ZfaColumnNode.fromTrusted(
      contractId: '$screenId.root',
      children: <UiNode>[
        for (final slot in slots)
          SlotUiNode.fromTrusted(
            contractId: '$screenId.${slot.name}',
            slotName: slot.name,
            slotParams: slot.params,
          ),
      ],
    ),
    initialLocalParams: const <String, Object?>{},
  );
}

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
