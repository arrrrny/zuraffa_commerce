import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  test('U16 retry re-runs a failing call until it succeeds', () async {
    var calls = 0;
    final retry = RetryMiddleware<int, int>(maxAttempts: 3);

    final result = await retry.intercept(1, ZfaContext.root(), (input, _) async {
      calls++;
      if (calls < 3) return Err(AppFailure.network(message: 'boom'));
      return Ok<int, AppFailure>(42);
    });

    expect(calls, 3);
    expect(result.valueOrNull, 42);
  });

  test('U17 retry gives up after maxAttempts', () async {
    var calls = 0;
    final retry = RetryMiddleware<int, int>(maxAttempts: 2);

    final result = await retry.intercept(1, ZfaContext.root(), (input, _) async {
      calls++;
      return Err(AppFailure.network(message: 'boom'));
    });

    expect(calls, 2);
    expect(result.errorOrNull, isA<AppFailure>());
  });

  test('U18 retry does not re-run a non-retryable failure', () async {
    var calls = 0;
    final retry = RetryMiddleware<int, int>(maxAttempts: 3);

    final result = await retry.intercept(1, ZfaContext.root(), (input, _) async {
      calls++;
      return Err(AppFailure.policyDenied(message: 'not allowed'));
    });

    expect(calls, 1);
    expect(result.errorOrNull, isA<AppFailure>());
  });
}
