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
/// Every slot becomes one `SlotUiNode` whose `contractId` is derived from its
/// path (`<screenId>.<slot>`), so identity is stable across reorder-free edits
/// and never comes from the wire payload. The root is a `ZfaColumnNode`.
///
/// Slots are server-declared, so the document is decoded at the data boundary
/// with the wire codec instead of being trusted into existence.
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
  return UiScreenDocument.fromWire(<String, Object?>{
    'screenId': screenId,
    'title': title,
    'schemaVersion': 1,
    'root': <String, Object?>{
      'nodeType': 'zfa_column_node',
      'contractId': '$screenId.root',
      'children': <Object?>[
        for (final slot in slots)
          <String, Object?>{
            'nodeType': 'slot_ui_node',
            'contractId': '$screenId.${slot.name}',
            'slotName': slot.name,
            'slotParams': slot.params,
          },
      ],
    },
    'initialLocalParams': const <String, Object?>{},
  }).fold(
    (document) => document,
    (error) => throw ArgumentError.value(
      error.violations,
      'slots',
      'storefront document failed boundary validation '
          '(${error.targetType})',
    ),
  );
}
