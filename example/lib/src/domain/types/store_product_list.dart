import 'package:zuraffa_commerce_example/src/domain/entities/store_product/store_product.dart';

/// The result of a catalog listing: a named type the use-case generator can
/// resolve to exactly one library (it rejects generic type expressions).
typedef StoreProductList = List<StoreProduct>;
