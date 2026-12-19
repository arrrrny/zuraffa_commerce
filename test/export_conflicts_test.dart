import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/plugins.dart';

void main() {
  test('every conflicted symbol resolves to exactly one declaration', () {
    // If two plugin packages exported the same name, these references would be
    // ambiguous and this file would fail to compile.
    final resolved = <Type>[
      EntityQuery,
      Freshness,
      EntitlementPatch,
      PortableSession,
      AuthCredentials,
    ];

    expect(resolved, hasLength(5));
  });

  test('the pinned ownership set is explicit in the barrel', () {
    final barrel = io.File('lib/plugins.dart').readAsStringSync();

    for (final hidden in <String>[
      'hide EntityQuery',
      'hide Freshness',
      'hide EntitlementPatch',
      'hide AuthCredentials, PortableSession',
    ]) {
      expect(barrel, contains(hidden), reason: '$hidden must stay pinned');
    }
  });

  test('the root barrel ownership set is pinned', () {
    final root = io.File('lib/zuraffa_commerce.dart').readAsStringSync();

    for (final hidden in <String>[
      'MockScenarioPolicy,',
      'SessionService,',
      'Permission,',
      'Role,',
      'Product,',
      'hide IsolateComputePool',
    ]) {
      expect(root, contains(hidden), reason: '$hidden must stay pinned');
    }
  });
}
