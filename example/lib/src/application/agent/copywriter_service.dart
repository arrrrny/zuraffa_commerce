import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Drafts promo copy for selected products, deterministically and without
/// touching the catalog.
final class CopywriterService {
  /// The draft for [products]; identical input yields identical output.
  Future<Result<String, AppFailure>> draft({
    required List<StoreProduct> products,
    required ZfaContext context,
  }) async {
    if (products.isEmpty) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'no products selected for a promo draft',
          violations: const [],
        ),
      );
    }
    final names = products.map((product) => product.title).join(' & ');
    final first = products.first;
    return Ok(
      'Meet $names - new from ${first.brand}. '
      'Shop the ${first.category} collection today.',
    );
  }
}
