import 'package:zuraffa_core/zuraffa_core.dart';

import 'commerce_browser_agent_port.dart';

/// Deterministic mock-first adapter for [CommerceBrowserAgentPort].
///
/// [state] drives every call; [now] is injected so observations are
/// reproducible in tests.
final class MockCommerceBrowserAgentPort implements CommerceBrowserAgentPort {
  MockCommerceBrowserAgentPort({
    required this.state,
    required DateTime Function() now,
    this.timeoutDelay = const Duration(milliseconds: 10),
    Future<void> Function(Duration)? delay,
  }) : // The named parameter is public (`now`) while the field is private, so an
       // initializing formal would make the public constructor unusable.
       // ignore: prefer_initializing_formals
       _now = now,
       _delay = delay ?? Future<void>.delayed;

  final CommerceScenarioState state;
  final Duration timeoutDelay;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _delay;

  @override
  Future<Result<CompetitorPrice?, AppFailure>> checkCompetitorPrice(
    Uri productUrl,
  ) {
    return _play<CompetitorPrice>(
      happyPath: () => (
        productUrl: productUrl,
        price: const ZfaMoney(amountMinor: 12999, currencyCode: 'USD'),
        observedAt: _now(),
      ),
    );
  }

  @override
  Future<Result<SupplierStock?, AppFailure>> probeSupplierStock({
    required String sku,
  }) {
    return _play<SupplierStock>(
      happyPath: () =>
          (sku: sku, available: 12, backordered: false, observedAt: _now()),
    );
  }

  /// One policy switch shared by every probe, so the two methods cannot drift.
  Future<Result<T?, AppFailure>> _play<T>({
    required T Function() happyPath,
  }) async {
    switch (state) {
      case CommerceScenarioState.happyPath:
        return Ok<T?, AppFailure>(happyPath());
      case CommerceScenarioState.empty:
        return Ok<T?, AppFailure>(null);
      case CommerceScenarioState.failure:
        return Err<T?, AppFailure>(
          AppFailure.network(
            message: 'mock network failure',
            code: 'mock.failure',
          ),
        );
      case CommerceScenarioState.timeout:
        await _delay(timeoutDelay);
        return Err<T?, AppFailure>(
          AppFailure.timeout(message: 'mock probe timed out'),
        );
      case CommerceScenarioState.cancelled:
        return Err<T?, AppFailure>(
          AppFailure.cancelled(message: 'mock probe cancelled'),
        );
    }
  }
}
