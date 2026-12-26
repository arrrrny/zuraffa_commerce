import 'dart:io';

import 'package:test/test.dart';

/// Suffix of generated sources that must never be swept or listed in the
/// mutation scope/backlog. Matches the issue's exclusion set.
const List<String> _generatedSuffixes = <String>[
  '.g.dart',
  '.zorphy.dart',
  '.g.theme.dart',
];

bool _isGenerated(String path) {
  final name = path.split('/').last;
  return _generatedSuffixes.any(name.endsWith);
}

/// Repo-root-relative path of a file, from an absolute path.
String _relative(String root, String absolute) =>
    absolute.substring(root.length + 1);

/// Walks `lib/src` and returns every hand-written `.dart` file (generated
/// sources excluded) as repo-root-relative POSIX paths.
Set<String> _handWrittenFiles(String root) {
  final handWritten = <String>{};
  final libSrc = Directory('$root/lib/src');
  if (!libSrc.existsSync()) return handWritten;

  void walk(Directory dir) {
    final entities = dir.listSync()..sort((a, b) => a.path.compareTo(b.path));
    for (final entity in entities) {
      if (entity is Directory) {
        walk(entity);
      } else if (entity is File && entity.path.endsWith('.dart')) {
        final rel = _relative(root, entity.path);
        if (!_isGenerated(rel)) handWritten.add(rel);
      }
    }
  }

  walk(libSrc);
  return handWritten;
}

/// Extracts the swept-source paths from a mutation-scope.xml manifest by
/// reading its `<file>…</file>` entries (the `<exclude>` section uses
/// `<regex>`, not `<file>`, so it cannot contaminate this set).
Set<String> _scopeFiles(String manifestPath) {
  if (!File(manifestPath).existsSync()) return <String>{};
  final xml = File(manifestPath).readAsStringSync();
  final files = <String>{};
  final fileRe = RegExp(r'<file>\s*(.*?)\s*</file>');
  for (final match in fileRe.allMatches(xml)) {
    files.add(match.group(1)!.trim());
  }
  return files;
}

/// Reads a `mutation-sweep-backlog.txt` of `<path><TAB><reason>` rows
/// (skipping blanks and `#` comments). A missing backlog means an empty one.
List<String> _backlogFiles(String backlogPath) {
  if (!File(backlogPath).existsSync()) return <String>[];
  return File(backlogPath)
      .readAsLinesSync()
      .where((line) {
        final trimmed = line.trim();
        return trimmed.isNotEmpty && !trimmed.startsWith('#');
      })
      .map((line) => line.split('\t').first.trim())
      .toSet()
      .toList();
}

void main() {
  test('every hand-written .dart under lib/src is accounted for exactly '
      'once in mutation-scope.xml or mutation-sweep-backlog.txt', () {
    // Locate the repo root from the test file upward to the nearest
    // pubspec.yaml, so the test is not cwd-dependent.
    var root = Directory.current;
    while (!File('${root.path}/pubspec.yaml').existsSync()) {
      final parent = root.parent;
      if (parent.path == root.path) {
        fail('could not locate a pubspec.yaml above $root');
      }
      root = parent;
    }
    root = Directory(root.path);

    final handWritten = _handWrittenFiles(root.path);
    expect(
      handWritten,
      isNotEmpty,
      reason: 'expected hand-written sources under lib/src, found none',
    );

    final scope = _scopeFiles('${root.path}/mutation-scope.xml');
    final backlog = _backlogFiles('${root.path}/mutation-sweep-backlog.txt')
        .toSet();

    // No file listed twice inside one manifest.
    expect(
      scope.length,
      scope.toSet().length,
      reason: 'mutation-scope.xml lists a file more than once',
    );
    expect(
      backlog.length,
      backlog.toSet().length,
      reason: 'mutation-sweep-backlog.txt lists a file more than once',
    );

    // Exactly one manifest owns each file: scope and backlog are disjoint.
    expect(
      scope.intersection(backlog),
      isEmpty,
      reason:
          'a file is listed in both mutation-scope.xml and '
          'mutation-sweep-backlog.txt: '
          '${scope.intersection(backlog).join(', ')}',
    );

    final accounted = <String>{...scope, ...backlog};

    // 100% accounting: nothing hand-written is unaccounted for.
    final unaccounted = handWritten.difference(accounted);
    expect(
      unaccounted,
      isEmpty,
      reason:
          'hand-written files under lib/src missing from both '
          'mutation-scope.xml and mutation-sweep-backlog.txt: '
          '${unaccounted.join('\n  ')}',
    );

    // No phantom, generated, or out-of-tree entries: every listed path is a
    // real, hand-written, lib/src file.
    for (final entry in accounted) {
      expect(
        _isGenerated(entry),
        isFalse,
        reason: 'generated file listed in the scope/backlog: $entry',
      );
      expect(
        entry.startsWith('lib/src/'),
        isTrue,
        reason: 'scope/backlog entry outside lib/src: $entry',
      );
      expect(
        File('${root.path}/$entry').existsSync(),
        isTrue,
        reason: 'scope/backlog entry does not exist: $entry',
      );
    }
  });
}
