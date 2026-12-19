import 'dart:convert';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// The shopper concierge: searches the catalog and proposes cart adds that
/// only execute through [ToolApprovalService].
final class ConciergeService {
  ConciergeService({
    required this.approvals,
    required this.priceOf,
    required this.stockOf,
  });

  final ToolApprovalService approvals;
  final int Function(String sku) priceOf;
  final int Function(String sku) stockOf;

  /// Products whose title matches a [query] word, priced at or under
  /// [maxPriceMinor], and in stock.
  Result<List<StoreProduct>, AppFailure> search({
    required List<StoreProduct> catalog,
    required String query,
    required int maxPriceMinor,
    required ZfaContext context,
  }) {
    if (maxPriceMinor < 0) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'max price must be non-negative: $maxPriceMinor',
          violations: const [],
        ),
      );
    }
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    return Ok(
      catalog
          .where(
            (product) =>
                words.any(product.title.toLowerCase().contains) &&
                priceOf(product.sku) <= maxPriceMinor &&
                stockOf(product.sku) > 0,
          )
          .toList(),
    );
  }

  /// Proposes adding [product] to the cart (no mutation before approval).
  Future<Result<ToolCall, AppFailure>> proposeAdd(
    StoreProduct product, {
    required ZfaContext context,
  }) => approvals.propose(
        agentSessionId: 'concierge',
        toolName: 'cart.add',
        argumentsJson: jsonEncode(<String, Object?>{'sku': product.sku}),
        context: context,
      );
}
