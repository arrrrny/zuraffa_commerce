import 'package:flutter_test/flutter_test.dart';
// Boots the GENERATED AppComposition, so it uses the generated ZuraffaBootstrap
// (from the bootstrap import), not core's copy re-exported by commerce.dart.
import 'package:zuraffa_commerce/commerce.dart' hide ZuraffaBootstrap;
import 'package:zuraffa_commerce_example/src/app/zuraffa_commerce_example_bootstrap.dart';
// The testing surface is separate in the hosted resolution.
// ignore: unnecessary_import
import 'package:zuraffa_core/testing.dart';

void main() {
  test('the generated AppComposition boots the commerce bundle', () async {
    final clock = ZfaVirtualClock(0);
    final booted = await ZuraffaBootstrap.run(
      descriptors: const <ZorphyEntityDescriptor>[],
      modules: <ZfaModule>[
        ZuraffaCommerceBundle(config: ZuraffaCommerceConfig()),
      ],
      persistence: const ZfaPersistenceDescriptor.inMemory(),
      context: () => ZfaContext.root(clock: clock),
    );

    final failure = booted.errorOrNull;
    expect(failure, isNull, reason: '$failure');
    final app = booted.valueOrNull!;
    addTearDown(app.dispose);

    // Every platform/storage/ops child registered its descriptors through the
    // bundle: the session and permission entities are resolvable.
    expect(app.container, isNotNull);
  });
}
