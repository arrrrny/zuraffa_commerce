import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/customer_profile/customer_profile.dart';

void main() {
  test('CustomerProfile equality keys on (tenantId, customerId)', () {
    CustomerProfile profile(String tenant, String customer) =>
        CustomerProfile.fromTrusted(
          tenantId: tenant,
          customerId: customer,
          displayName: 'Ada',
          email: 'ada@example.com',
        );

    expect(profile('t1', 'c1'), profile('t1', 'c1'));
    expect(profile('t1', 'c1').hashCode, profile('t1', 'c1').hashCode);
    expect(profile('t1', 'c1'), isNot(profile('t2', 'c1')));
    expect(profile('t1', 'c1'), isNot(profile('t1', 'c2')));
  });
}
