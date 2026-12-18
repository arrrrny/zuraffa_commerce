import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('gates');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  String repoRoot() {
    var dir = Directory.current;
    while (!File('${dir.path}/scripts/gates.sh').existsSync()) {
      final parent = dir.parent;
      if (parent.path == dir.path) {
        throw StateError('repo root with scripts/gates.sh not found');
      }
      dir = parent;
    }
    return dir.path;
  }

  Future<({int exit, List<Map<String, Object?>> lines})> runGates(
    String gates,
  ) async {
    final out = '${dir.path}/gates.jsonl';
    final result = await Process.run(
      'bash',
      ['scripts/gates.sh'],
      workingDirectory: repoRoot(),
      environment: {'GATES': gates, 'GATES_OUT': out},
    );
    final lines = File(out)
        .readAsLinesSync()
        .where((line) => line.trim().isNotEmpty)
        .map((line) => jsonDecode(line) as Map<String, Object?>)
        .toList();
    return (exit: result.exitCode, lines: lines);
  }

  test(
    'U20 a recorded gate line carries name, command, exit and outcome',
    () async {
      final run = await runGates('ok-gate|true');

      final line = run.lines.single;
      expect(line['gate'], 'ok-gate');
      expect(line['command'], 'true');
      expect(line['exitCode'], 0);
      expect(line['outcome'], 'green');
    },
  );

  test(
    'U21 a not-run gate carries a reason and never counts as green',
    () async {
      final run = await runGates('missing|definitely-not-a-command-xyz');

      final line = run.lines.single;
      expect(line['outcome'], 'not-run');
      expect(line['reason'], isNotEmpty);
      expect(run.exit, 0);
    },
  );

  test('U22 the script stops at the first red gate', () async {
    final run = await runGates('bad|false\nafter|true');

    expect(run.exit, 1);
    expect(run.lines, hasLength(1));
    expect(run.lines.single['gate'], 'bad');
    expect(run.lines.single['outcome'], 'red');
  });
}
