import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Issue #141: the root suite gate runs the full suite at concurrency 2, and
/// test/gates/gates_test.dart's first test — which shells out to
/// `dart run api_summary:api_summary --check` — deadlocks the runner under
/// that parallelism (idle-killed at 900s; pre-existing on master). The
/// coverage/mutation jobs were already moved to concurrency 1 by #136; the
/// root-suite job was not. The root suite is driven by the pinned reusable
/// workflow's `test-concurrency` input, which the `ci` job in
/// .github/workflows/ci.yml supplies — it must be 1.
void main() {
  test('the ci job runs the root suite at concurrency 1, not 2', () {
    final ci = File('.github/workflows/ci.yml').readAsStringSync();
    expect(
      ci,
      contains('test-concurrency: 1'),
      reason:
          'the ci job must request test-concurrency 1 for the root suite '
          '(#141)',
    );
    expect(
      ci,
      isNot(contains('test-concurrency: 2')),
      reason:
          'the ci job must not run the root suite at concurrency 2 '
          '(#141 deadlock)',
    );
  });
}
