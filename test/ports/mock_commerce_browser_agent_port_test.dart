import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce/src/ports/commerce_browser_agent_port.dart';
import 'package:zuraffa_commerce/src/ports/mock_commerce_browser_agent_port.dart';

void main() {
  final productUrl = Uri.parse(
    'https://competitor.example/products/trail-shoe',
  );
  final at = DateTime.utc(2026, 12, 17, 12);

  test('checkCompetitorPrice returns a price on happyPath', () async {
    final port = MockCommerceBrowserAgentPort(
      state: CommerceScenarioState.happyPath,
      now: () => at,
    );

    final result = await port.checkCompetitorPrice(productUrl);

    expect(result, isA<Ok<CompetitorPrice?, AppFailure>>());
    final price = (result as Ok<CompetitorPrice?, AppFailure>).value;
    expect(price?.productUrl, productUrl);
    expect(price?.price.amountMinor, 12999);
    expect(price?.price.currencyCode, 'USD');
    expect(price?.observedAt, at);
  });

  test('the timeout delay defaults to ten milliseconds', () {
    final port = MockCommerceBrowserAgentPort(
      state: CommerceScenarioState.happyPath,
      now: () => at,
    );

    expect(port.timeoutDelay, const Duration(milliseconds: 10));
  });

  test('probeSupplierStock returns stock on happyPath', () async {
    final port = MockCommerceBrowserAgentPort(
      state: CommerceScenarioState.happyPath,
      now: () => at,
    );

    final result = await port.probeSupplierStock(sku: 'SKU-1');

    expect(result, isA<Ok<SupplierStock?, AppFailure>>());
    final stock = (result as Ok<SupplierStock?, AppFailure>).value;
    expect(stock?.sku, 'SKU-1');
    expect(stock?.available, 12);
    expect(stock?.backordered, isFalse);
    expect(stock?.observedAt, at);
  });

  test(
    'probeSupplierStock returns the specific AppFailure on failure',
    () async {
      final port = MockCommerceBrowserAgentPort(
        state: CommerceScenarioState.failure,
        now: () => at,
      );

      final result = await port.probeSupplierStock(sku: 'SKU-1');

      expect(result, isA<Err<SupplierStock?, AppFailure>>());
      final failure = (result as Err<SupplierStock?, AppFailure>).failure;
      expect(failure.code, 'mock.failure');
    },
  );

  test(
    'timeout resolves to a timeout failure within the bounded budget',
    () async {
      final port = MockCommerceBrowserAgentPort(
        state: CommerceScenarioState.timeout,
        now: () => at,
        // The delay is injected: no real sleep in the test (finding 6).
        delay: (_) async {},
      );

      final result = await port.checkCompetitorPrice(productUrl);

      expect(result, isA<Err<CompetitorPrice?, AppFailure>>());
      final failure = (result as Err<CompetitorPrice?, AppFailure>).failure;
      expect(failure.message.toLowerCase(), contains('timed out'));
    },
  );

  test('cancelled resolves to a cancelled failure', () async {
    final port = MockCommerceBrowserAgentPort(
      state: CommerceScenarioState.cancelled,
      now: () => at,
    );

    final result = await port.probeSupplierStock(sku: 'SKU-1');

    expect(result, isA<Err<SupplierStock?, AppFailure>>());
    final failure = (result as Err<SupplierStock?, AppFailure>).failure;
    expect(failure.message.toLowerCase(), contains('cancel'));
  });

  test('empty yields an empty result instead of throwing', () async {
    final port = MockCommerceBrowserAgentPort(
      state: CommerceScenarioState.empty,
      now: () => at,
    );

    final price = await port.checkCompetitorPrice(productUrl);
    final stock = await port.probeSupplierStock(sku: 'SKU-1');

    expect(price, isA<Ok<CompetitorPrice?, AppFailure>>());
    expect((price as Ok<CompetitorPrice?, AppFailure>).value, isNull);
    expect(stock, isA<Ok<SupplierStock?, AppFailure>>());
    expect((stock as Ok<SupplierStock?, AppFailure>).value, isNull);
  });

  test('no port signature references a private-registry type', () {
    final source = File('lib/src/ports/commerce_browser_agent_port.dart')
        .readAsStringSync();
    expect(source, isNot(contains('package:zuraffa_browser')));

    final packageConfig = File('.dart_tool/package_config.json')
        .readAsStringSync();
    expect(packageConfig, isNot(contains('"name": "zuraffa_browser')));
  });
}
