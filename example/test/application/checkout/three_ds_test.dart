import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/three_ds.dart';

void main() {
  ThreeDsChallenge challenge([String checkoutId = 'co-1']) => ThreeDsChallenge(
    acsUrl: Uri.parse('https://acs.example.test/3ds/$checkoutId'),
    paymentRef: 'pay-$checkoutId',
    amount: const ZfaMoney(amountMinor: 12999, currencyCode: 'USD'),
  );

  group('scripted 3DS verifier', () {
    test(
      'U1 answers its verdicts in order and records every challenge',
      () async {
        final verifier = ScriptedThreeDsChallenge(
          verdicts: const <ThreeDsVerdict>[
            ThreeDsVerdict.declined,
            ThreeDsVerdict.approved,
          ],
        );

        expect(
          (await verifier.verify(challenge())).valueOrNull,
          ThreeDsVerdict.declined,
        );
        expect(
          (await verifier.verify(challenge('co-2'))).valueOrNull,
          ThreeDsVerdict.approved,
        );

        expect(verifier.challenges.map((c) => c.paymentRef), <String>[
          'pay-co-1',
          'pay-co-2',
        ]);
      },
    );

    test('U2 an exhausted script approves by default', () async {
      final verifier = ScriptedThreeDsChallenge(
        verdicts: const <ThreeDsVerdict>[ThreeDsVerdict.declined],
      );

      await verifier.verify(challenge());
      final second = await verifier.verify(challenge('co-2'));

      expect(second.valueOrNull, ThreeDsVerdict.approved);
    });

    test('U3 a scripted failure answers typed, never a verdict', () async {
      final verifier = ScriptedThreeDsChallenge(
        failure: AppFailure.network(message: 'bank unreachable'),
      );

      final result = await verifier.verify(challenge());

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.message, 'bank unreachable');
    });
  });
}
