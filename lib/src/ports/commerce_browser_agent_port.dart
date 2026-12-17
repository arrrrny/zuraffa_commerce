import 'package:zuraffa_core/zuraffa_core.dart';

/// Deterministic scenario states the commerce mock adapter can play.
///
/// The fleet's `MockScenarioPolicy` is an agent-scoped union (nominal /
/// failing / corrupt / crash); commerce probes need their own five-state
/// policy, so this enum is the commerce equivalent.
enum CommerceScenarioState { happyPath, empty, failure, timeout, cancelled }

/// A competitor's observed price for a product page.
typedef CompetitorPrice = ({
  Uri productUrl,
  ZfaMoney price,
  DateTime observedAt,
});

/// A supplier's observed stock for a SKU.
typedef SupplierStock = ({
  String sku,
  int available,
  bool backordered,
  DateTime observedAt,
});

/// Capability seam for browser-agent commerce probes.
///
/// Pure Dart: no browser package type appears in any signature, so the
/// private-registry `zuraffa_browser_*` packages never leak into the published
/// dependency graph. A future `zuraffa_browser_agent` adapter implements this
/// port without any consumer change.
abstract interface class CommerceBrowserAgentPort {
  /// The competitor's price for [productUrl], or `null` when none was found.
  Future<Result<CompetitorPrice?, AppFailure>> checkCompetitorPrice(
    Uri productUrl,
  );

  /// The supplier's stock for [sku], or `null` when the SKU is unknown.
  Future<Result<SupplierStock?, AppFailure>> probeSupplierStock({
    required String sku,
  });
}
