import 'dart:io';

/// The repository root, found by walking up until [marker] exists.
String repoRoot({String marker = 'scripts/gates.sh'}) {
  var current = Directory.current;
  while (!File('${current.path}/$marker').existsSync()) {
    final parent = current.parent;
    if (parent.path == current.path) {
      throw StateError('repo root with $marker not found');
    }
    current = parent;
  }
  return current.path;
}
