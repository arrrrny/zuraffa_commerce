import 'dart:convert';
import 'dart:io';

/// The package names resolved into the running test's package graph.
///
/// Read from `.dart_tool/package_config.json`. This is a MANIFEST guard, not
/// an export proof: every package declared in `pubspec.yaml` resolves whether
/// or not a barrel exports it. What proves an export is the barrel test's
/// type reference - it fails to compile when the export is lost.
Set<String> resolvedPackageNames() {
  final config = jsonDecode(
    File('.dart_tool/package_config.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final packages = (config['packages']! as List<Object?>)
      .cast<Map<String, Object?>>();
  return <String>{for (final package in packages) package['name']! as String};
}
