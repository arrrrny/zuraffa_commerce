import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

/// Plays the five commerce scenario states over the seeded catalog.
///
/// Every transport-backed read in the example answers through one driver, so
/// the five states behave identically everywhere (FR-013). Time and delay are
/// injected, keeping the states deterministic in tests.
final class ScenarioDriver {
  ScenarioDriver({
    required this.state,
    DateTime Function()? now,
    Future<void> Function(Duration)? delay,
    this.timeoutDelay = const Duration(milliseconds: 5),
  }) : _now = now ?? DateTime.now,
       _delay = delay ?? Future<void>.delayed;

  final CommerceScenarioState state;
  final Duration timeoutDelay;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _delay;

  /// The observation instant this driver stamps on results.
  DateTime get at => _now();

  /// The catalog as this state serves it.
  Future<Result<List<StoreProduct>, AppFailure>> catalog() async {
    switch (state) {
      case CommerceScenarioState.happyPath:
        return Ok<List<StoreProduct>, AppFailure>(FakeCatalog.products());
      case CommerceScenarioState.empty:
        return const Ok<List<StoreProduct>, AppFailure>(<StoreProduct>[]);
      case CommerceScenarioState.failure:
        return Err<List<StoreProduct>, AppFailure>(
          AppFailure.network(message: 'mock network failure'),
        );
      case CommerceScenarioState.timeout:
        await _delay(timeoutDelay);
        return Err<List<StoreProduct>, AppFailure>(
          AppFailure.timeout(message: 'mock catalog timed out'),
        );
      case CommerceScenarioState.cancelled:
        return Err<List<StoreProduct>, AppFailure>(
          AppFailure.cancelled(message: 'mock catalog cancelled'),
        );
    }
  }
}
