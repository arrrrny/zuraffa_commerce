import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
// The testing surface is separate in the hosted resolution.
// ignore: unnecessary_import
import 'package:zuraffa_commerce/testing.dart';

void main() {
  test('E19 dedupe collapses concurrent identical calls', () async {
    final dedupe = DedupeMiddleware<int, int>(digest: (input) => 'key-$input');
    final gate = Completer<void>();
    var runs = 0;

    Future<Result<int, AppFailure>> next(int input, ZfaContext context) async {
      runs++;
      await gate.future;
      return Ok<int, AppFailure>(input);
    }

    final first = dedupe.intercept(1, ZfaContext.root(), next);
    final second = dedupe.intercept(1, ZfaContext.root(), next);
    gate.complete();
    final results = await Future.wait([first, second]);

    expect(runs, 1);
    expect(results.map((result) => result.valueOrNull), [1, 1]);
  });

  test('E20 the breaker opens at the threshold and closes after the reset '
      'timeout', () async {
    final clock = ZfaVirtualClock(0);
    final breaker = CircuitBreakerMiddleware<int, int>(
      clock: clock,
      failureThreshold: 2,
    );
    var calls = 0;

    Future<Result<int, AppFailure>> failing(
      int input,
      ZfaContext context,
    ) async {
      calls++;
      return Err(AppFailure.network(message: 'down'));
    }

    await breaker.intercept(1, ZfaContext.root(), failing);
    await breaker.intercept(2, ZfaContext.root(), failing);
    final open = await breaker.intercept(3, ZfaContext.root(), failing);

    expect(calls, 2);
    expect(open.errorOrNull, isA<AppFailure>());

    clock.advance(const Duration(seconds: 31));
    var succeeded = 0;
    final half = await breaker.intercept(4, ZfaContext.root(), (
      input,
      _,
    ) async {
      succeeded++;
      return Ok<int, AppFailure>(42);
    });

    expect(succeeded, 1);
    expect(half.valueOrNull, 42);
  });
}
