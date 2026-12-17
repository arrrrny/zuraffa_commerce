import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the PUBLISHED manifest (`pubspec.yaml`) against the constitution's
/// dependency rules. The machine-local `pubspec_overrides.yaml` is not read
/// here on purpose: it never ships.
void main() {
  group('published manifest hygiene', () {
    late String manifest;

    setUpAll(() {
      manifest = File('pubspec.yaml').readAsStringSync();
    });

    test('declares no dependency_overrides', () {
      expect(manifest, isNot(contains('dependency_overrides:')));
    });

    test('declares no private registry host', () {
      expect(manifest, isNot(contains('pub.zuzu.dev')));
    });

    test('declares no banned legacy package', () {
      const banned = <String>[
        'go_router',
        'get_it',
        'provider',
        'hive_ce',
        'hive_ce_generator',
        'json_serializable',
        'zuraffa_inappwebview',
      ];
      for (final name in banned) {
        expect(
          manifest,
          isNot(
            contains(RegExp('^\\s+${RegExp.escape(name)}:', multiLine: true)),
          ),
          reason: '$name is permanently banned',
        );
      }
    });
  });
}
