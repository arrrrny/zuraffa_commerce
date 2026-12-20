import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _banned = <String>[
  'go_router',
  'get_it',
  'provider',
  'hive_ce',
  'hive_ce_generator',
  'json_serializable',
  'zuraffa_inappwebview',
];

void main() {
  test('the API golden matches the public surface', () async {
    if (File('pubspec_overrides.yaml').existsSync()) {
      markTestSkipped('local overrides: the golden is the CI contract');
      return;
    }
    final result = await Process.run('dart', <String>[
      'run',
      'api_summary:api_summary',
      '--check',
    ]);

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('root and example manifests contain no banned package', () {
    for (final manifest in <String>['pubspec.yaml', 'example/pubspec.yaml']) {
      final text = File(manifest).readAsStringSync();
      for (final name in _banned) {
        expect(
          text,
          isNot(
            contains(RegExp('^\\s+${RegExp.escape(name)}:', multiLine: true)),
          ),
          reason: '$manifest declares $name',
        );
      }
    }
  });

  test('CI is SHA-pinned and local CI wires the fleet gate', () {
    final localCi = File('scripts/local_ci.sh').readAsStringSync();
    expect(localCi, contains('zuraffa_ci:local_ci'));

    final pin = RegExp(r'uses: [^\n]+@[0-9a-f]{40}\b');
    for (final workflow in <String>['ci.yml', 'mutation.yml']) {
      final text = File('.github/workflows/$workflow').readAsStringSync();
      expect(
        pin.allMatches(text),
        isNotEmpty,
        reason: '$workflow must pin every reusable workflow to a SHA',
      );
    }
  });

  test('CI gates coverage for both packages', () {
    final ci = File('.github/workflows/ci.yml').readAsStringSync();
    expect(
      ci,
      contains('sh scripts/check_coverage.sh root'),
      reason: 'the root package coverage gate must run in CI',
    );
    expect(
      ci,
      contains('sh ../scripts/check_coverage.sh example'),
      reason: 'the example coverage gate must run in CI',
    );
  });
}
