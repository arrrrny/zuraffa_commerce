import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config_x.dart';

// Kills the `endpoint == null` early-return mutant in
// zuraffa_commerce_config_x.dart::validate (flipped to `!= null`): a null
// endpoint must short-circuit to Ok without touching the null URI, and an
// invalid non-null endpoint must be rejected rather than accepted early.
void main() {
  test(
    'validate: null endpoint short-circuits to Ok without touching the URI',
    () {
      final config = ZuraffaCommerceConfig(); // vendureEndpoint == null
      expect(config.vendureEndpoint, isNull);
      expect(() => config.validate(), returnsNormally);
      expect(config.validate(), isA<Ok<void, AppFailure>>());
    },
  );

  test(
    'validate: invalid non-null endpoints are rejected, not accepted early',
    () {
      expect(
        ZuraffaCommerceConfig(vendureEndpoint: Uri.parse('ftp://shop.example'))
            .validate(),
        isA<Err<void, AppFailure>>(),
        reason: 'non-http scheme',
      );
      expect(
        ZuraffaCommerceConfig(vendureEndpoint: Uri.parse('shop-api'))
            .validate(),
        isA<Err<void, AppFailure>>(),
        reason: 'relative URI',
      );
      expect(
        ZuraffaCommerceConfig(vendureEndpoint: Uri.parse('https:///shop-api'))
            .validate(),
        isA<Err<void, AppFailure>>(),
        reason: 'absolute URI with an empty host',
      );
    },
  );

  test('validate: accepts a valid absolute https endpoint', () {
    expect(
      ZuraffaCommerceConfig(
        vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
      ).validate(),
      isA<Ok<void, AppFailure>>(),
    );
  });

  test(
    'validate: accepts a valid absolute http endpoint (scheme allowlist)',
    () {
      expect(
        ZuraffaCommerceConfig(
          vendureEndpoint: Uri.parse('http://shop.example/shop-api'),
        ).validate(),
        isA<Ok<void, AppFailure>>(),
      );
    },
  );
}
