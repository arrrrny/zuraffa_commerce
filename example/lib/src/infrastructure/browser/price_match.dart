import 'package:zuraffa_commerce/zuraffa_commerce.dart';

/// Competitor price probing through the browser-agent seam.
final class PriceMatchService {
  PriceMatchService({required this.agent});

  final CommerceBrowserAgentPort agent;

  /// The competitor's price for [productUrl], or a typed failure.
  ///
  /// [context] is optional until this probe observes cancellation or
  /// telemetry; a caller may still pass its context.
  Future<Result<ZfaMoney, AppFailure>> competitorPrice(
    Uri productUrl, [
    ZfaContext? context,
  ]) async {
    final result = await agent.checkCompetitorPrice(productUrl);
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value == null) {
          return Err(
            AppFailure.notFound(message: 'no competitor price for $productUrl'),
          );
        }
        return Ok(value.price);
    }
  }
}
