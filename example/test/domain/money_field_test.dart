import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  test('a raw double in a money field is a typed boundary error', () {
    // 12.5 is not an integer minor-unit amount: the ZfaMoney boundary must
    // refuse it instead of rounding it silently.
    final result = ZfaMoney.fromWire(<String, Object?>{
      'amountMinor': 12.5,
      'currencyCode': 'USD',
    });

    expect(result, isA<BoundaryErr<ZfaMoney>>());
  });

  test('an integer minor-unit amount decodes', () {
    final result = ZfaMoney.fromWire(<String, Object?>{
      'amountMinor': 1250,
      'currencyCode': 'USD',
    });

    expect(result.valueOrNull?.amountMinor, 1250);
  });
}
