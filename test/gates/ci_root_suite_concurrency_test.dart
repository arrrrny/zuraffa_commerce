import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Issue #141: the root suite gate runs the full suite at concurrency 2, and
/// test/gates/gates_test.dart's first test — which shells out to
/// `dart run api_summary:api_summary --check` — deadlocks the runner under
/// that parallelism (idle-killed at 900s; pre-existing on master). The
/// coverage/mutation jobs were already moved to concurrency 1 by #136; the
/// root-suite job was not. The root suite is driven by the pinned reusable
/// workflow's `test-concurrency` input, which the `ci` job in
/// .github/workflows/ci.yml supplies — it must be 1. The root-coverage gate
/// re-runs the same root suite through `zci coverage`, which defaults to 2,
/// so scripts/check_coverage.sh must pin the root coverage path to 1 too.
/// #144 review.
void main() {
  test('the ci job runs the root suite at concurrency 1, not 2', () {
    final ci = File('.github/workflows/ci.yml').readAsStringSync();
    // Anchor to the ci job's own mapping rather than the whole file: a
    // reformat, a comment, or another job carrying the string must not
    // false-fail this guard (the #144 review nitpick).
    final ciJob = _jobBlock(ci, 'ci');
    final concurrency = _mappingValue(ciJob, 'test-concurrency');
    expect(
      concurrency,
      '1',
      reason:
          'the ci job must request test-concurrency 1 for the root '
          'suite (#141)',
    );
  });

  test('the root coverage path requests concurrency 1, not the default 2', () {
    final script = File('scripts/check_coverage.sh').readAsStringSync();
    // The root-coverage gate re-runs the root suite through zci coverage,
    // which defaults to concurrency 2 and would reproduce the #141 deadlock;
    // the root branch of the package switch must pin it to 1.
    final rootBranch = _caseBranch(script, 'root');
    expect(
      rootBranch,
      contains('--test-concurrency 1'),
      reason:
          'the root coverage path must pass --test-concurrency 1 to zci '
          'coverage (#141 / #144 review)',
    );
    expect(
      script,
      isNot(contains('--test-concurrency 2')),
      reason:
          'no coverage path may request the deadlock-inducing concurrency '
          '2 (#141)',
    );
  });
}

/// Text of the named job block in a workflow file: from the job key line up
/// to the next job key at the same indent, so assertions stay scoped to that
/// job's mapping.
String _jobBlock(String workflowText, String jobName) {
  final lines = workflowText.split('\n');
  final thisJob = RegExp('^  ${RegExp.escape(jobName)}:\\s*\$');
  final nextJob = RegExp(r'^  [A-Za-z0-9_.-]+:\s*$');
  var start = -1;
  for (var i = 0; i < lines.length; i++) {
    if (thisJob.hasMatch(lines[i])) {
      start = i;
      break;
    }
  }
  expect(
    start,
    greaterThanOrEqualTo(0),
    reason: 'job "$jobName" not found in workflow',
  );
  var stop = lines.length;
  for (var i = start + 1; i < lines.length; i++) {
    if (nextJob.hasMatch(lines[i])) {
      stop = i;
      break;
    }
  }
  return lines.sublist(start, stop).join('\n');
}

/// Scalar value of `key: value` in job-scoped text, surrounding quotes
/// stripped, or null when absent.
String? _mappingValue(String block, String key) {
  final match = RegExp(
    '^\\s+${RegExp.escape(key)}:\\s*([^\\s#]+)',
    multiLine: true,
  ).firstMatch(block);
  if (match == null) return null;
  var value = match.group(1)!;
  // Strip one layer of surrounding single or double quotes, if present.
  if (value.length >= 2) {
    final first = value[0];
    final last = value[value.length - 1];
    if ((first == '"' && last == '"') || (first == "'" && last == "'")) {
      value = value.substring(1, value.length - 1);
    }
  }
  return value;
}

/// Text of the `keyword)` branch of a shell case statement, up to its `;;`.
String _caseBranch(String script, String keyword) {
  final lines = script.split('\n');
  final branchStart = RegExp('^\\s*${RegExp.escape(keyword)}\\s*\\)');
  var start = -1;
  for (var i = 0; i < lines.length; i++) {
    if (branchStart.hasMatch(lines[i])) {
      start = i;
      break;
    }
  }
  expect(
    start,
    greaterThanOrEqualTo(0),
    reason: 'case branch "$keyword" not found',
  );
  var stop = lines.length;
  final endPattern = RegExp(r'^\s*;;');
  for (var i = start + 1; i < lines.length; i++) {
    if (endPattern.hasMatch(lines[i])) {
      stop = i;
      break;
    }
  }
  return lines.sublist(start, stop).join('\n');
}
