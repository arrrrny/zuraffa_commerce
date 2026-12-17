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
    expect(price?.price.currencyCode, 'USD');
    expect(price?.observedAt, at);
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
        timeoutDelay: const Duration(milliseconds: 5),
      );

      final stopwatch = Stopwatch()..start();
      final result = await port.checkCompetitorPrice(productUrl);
      stopwatch.stop();

      expect(result, isA<Err<CompetitorPrice?, AppFailure>>());
      final failure = (result as Err<CompetitorPrice?, AppFailure>).failure;
      expect(failure.message.toLowerCase(), contains('timed out'));
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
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
