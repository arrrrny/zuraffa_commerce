import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/scenario_driver.dart';

void main() {
  final at = DateTime.utc(2026, 12, 17, 12);

  ScenarioDriver driver(CommerceScenarioState state) =>
      ScenarioDriver(state: state, now: () => at, delay: (_) async {});

  test('happyPath serves the seeded catalog', () async {
    final result = await driver(CommerceScenarioState.happyPath).catalog();

    expect(result, isA<Ok<List<StoreProduct>, AppFailure>>());
    expect((result as Ok<List<StoreProduct>, AppFailure>).value, isNotEmpty);
  });

  test('U44 the driver stamps its observation instant', () {
    expect(driver(CommerceScenarioState.happyPath).at, at);
  });

  test('empty serves an empty catalog, not an error', () async {
    final result = await driver(CommerceScenarioState.empty).catalog();

    expect(result, isA<Ok<List<StoreProduct>, AppFailure>>());
    expect((result as Ok<List<StoreProduct>, AppFailure>).value, isEmpty);
  });

  test('failure yields a typed network failure', () async {
    final result = await driver(CommerceScenarioState.failure).catalog();

    expect(result, isA<Err<List<StoreProduct>, AppFailure>>());
    expect(
      (result as Err<List<StoreProduct>, AppFailure>).failure,
      isA<AppFailure>(),
    );
  });

  test('timeout yields a timeout failure through the injected delay', () async {
    final delays = <Duration>[];
    final port = ScenarioDriver(
      state: CommerceScenarioState.timeout,
      now: () => at,
      delay: (duration) async => delays.add(duration),
    );

    final result = await port.catalog();

    expect(result, isA<Err<List<StoreProduct>, AppFailure>>());
    expect(
      (result as Err<List<StoreProduct>, AppFailure>).failure.message
          .toLowerCase(),
      contains('timed out'),
    );
    expect(delays, <Duration>[port.timeoutDelay]);
  });

  test('cancelled yields a cancelled failure', () async {
    final result = await driver(CommerceScenarioState.cancelled).catalog();

    expect(result, isA<Err<List<StoreProduct>, AppFailure>>());
    expect(
      (result as Err<List<StoreProduct>, AppFailure>).failure.message
          .toLowerCase(),
      contains('cancel'),
    );
  });
}
