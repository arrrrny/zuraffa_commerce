import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('release');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  String repoRoot() {
    var current = Directory.current;
    while (!File('${current.path}/scripts/release_checklist.sh').existsSync()) {
      final parent = current.parent;
      if (parent.path == current.path) {
        throw StateError('repo root not found');
      }
      current = parent;
    }
    return current.path;
  }

  Future<({int exit, List<Map<String, Object?>> lines})> runRelease(
    String steps,
  ) async {
    final out = '${dir.path}/release.jsonl';
    final result = await Process.run(
      'bash',
      ['scripts/release_checklist.sh'],
      workingDirectory: repoRoot(),
      environment: {'RELEASE_STEPS': steps, 'RELEASE_OUT': out},
    );
    final lines = File(out)
        .readAsLinesSync()
        .where((line) => line.trim().isNotEmpty)
        .map((line) => jsonDecode(line) as Map<String, Object?>)
        .toList();
    return (exit: result.exitCode, lines: lines);
  }

  test('U1 a recorded step line carries name, command, exit and outcome',
      () async {
    final run = await runRelease('ok-step|true');

    final line = run.lines.single;
    expect(line['gate'], 'ok-step');
    expect(line['command'], 'true');
    expect(line['exitCode'], 0);
    expect(line['outcome'], 'green');
  });

  test('U2 the script stops at the first red step', () async {
    final run = await runRelease('bad|false\nafter|true');

    expect(run.exit, 1);
    expect(run.lines, hasLength(1));
    expect(run.lines.single['gate'], 'bad');
    expect(run.lines.single['outcome'], 'red');
  });
}
