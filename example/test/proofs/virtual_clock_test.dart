import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';

void main() {
  test('U10 the virtual clock makes a TTL expiry deterministic', () {
    final clock = ZfaVirtualClock(0);
    final start = clock.now;
    final expiresAt = start.add(const Duration(minutes: 5));

    expect(expiresAt.isAfter(clock.now), isTrue);

    clock.advance(const Duration(minutes: 4));
    expect(expiresAt.isAfter(clock.now), isTrue);

    clock.advance(const Duration(minutes: 1));
    expect(expiresAt.isAfter(clock.now), isFalse);

    // Same seed, same timeline: no wall clock involved.
    final twin = ZfaVirtualClock(0);
    twin.advance(const Duration(minutes: 5));
    expect(twin.now, clock.now);
  });
}
