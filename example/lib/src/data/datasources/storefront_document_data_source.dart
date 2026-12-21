import 'package:zuraffa_core/zuraffa_core.dart';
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
/// This is the data boundary: the server payload is decoded into trusted
/// [UiNode]s here, and the presentation layer only renders the typed
/// document. Every slot becomes one [SlotUiNode] whose `contractId` is
/// derived from its path (`<screenId>.<slot>`), so identity is stable across
/// reorder-free edits and never comes from the wire payload. The root is a
/// [ZfaColumnNode].
///
/// A malformed payload (a duplicate slot name, or one named `root`) is
/// answered as a typed [AppFailure.boundaryViolation] carrying the offending
/// [FieldViolation]s, never thrown: the presentation branches on the
/// [Result] and renders the failure.
Result<UiScreenDocument, AppFailure> buildStorefrontDocument({
  required String screenId,
  required String title,
  required List<StorefrontSlot> slots,
}) {
  final names = <String>{};
  for (final slot in slots) {
    if (slot.name == 'root' || !names.add(slot.name)) {
      return Err<UiScreenDocument, AppFailure>(
        AppFailure.boundaryViolation(
          message:
              'storefront slot names must be unique and must not be "root"',
          violations: <FieldViolation>[
            FieldViolation(
              path: '/slots',
              expected: 'unique slot names, none "root"',
              actual: slot.name,
            ),
          ],
        ),
      );
    }
  }
  return Ok<UiScreenDocument, AppFailure>(
    UiScreenDocument.fromTrusted(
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
    ),
  );
}
