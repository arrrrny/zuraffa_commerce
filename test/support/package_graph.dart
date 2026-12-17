import 'dart:convert';
import 'dart:io';

/// The package names resolved into the running test's package graph.
///
/// Read from `.dart_tool/package_config.json` so a barrel test asserts that a
/// bundled package is really resolved, not merely named in an export line.
Set<String> resolvedPackageNames() {
  final config =
      jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
          as Map<String, Object?>;
  final packages = (config['packages']! as List<Object?>)
      .cast<Map<String, Object?>>();
  return <String>{
    for (final package in packages) package['name']! as String,
  };
}
