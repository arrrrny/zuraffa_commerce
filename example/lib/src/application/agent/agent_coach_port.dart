import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// The clean capability port for the AI assistant.
///
/// The presentation layer depends on this and on nothing else: it names no
/// `zuraffa_agent` type. The agent, its tools, governance, market propagation
/// and the X-Ray inspector are implementation details behind it, swappable for
/// a deterministic replay (see `AgentCoach`) without the port moving.
abstract interface class CoachPort {
  /// A shopper question, e.g. "Find waterproof running shoes under 150 EUR".
  ///
  /// [market] carries the currency/locale the answer is priced and phrased in.
  Future<Result<CoachReply, AppFailure>> shopperQuestion(
    String question, {
    required ZfaMarketContext market,
    ZfaContext? context,
  });

  /// Drafts promo copy for [products] (Merchant Assistant).
  Future<Result<CoachReply, AppFailure>> draftPromoCopy(
    List<StoreProduct> products, {
    required ZfaMarketContext market,
    ZfaContext? context,
  });

  /// Explains what a promo ([promoCode]) does and how it performs on
  /// [products] (Merchant Assistant).
  Future<Result<CoachReply, AppFailure>> explainPromo(
    String promoCode, {
    List<StoreProduct>? products,
    required ZfaMarketContext market,
    ZfaContext? context,
  });
}

/// One assistant answer: scrubbed text, any structured references, and the
/// minor-unit spend the turn recorded against the cost ledger.
class CoachReply {
  const CoachReply({
    required this.text,
    this.products,
    this.promotion,
    this.costMinor = 0,
  });

  final String text;

  /// Products the answer is about, when the assistant surfaced any.
  final List<StoreProduct>? products;

  /// The promotion the answer explains, when it explained one.
  final PromotionRule? promotion;

  /// Spend recorded for this turn (minor units), for the ledger cap.
  final int costMinor;
}
