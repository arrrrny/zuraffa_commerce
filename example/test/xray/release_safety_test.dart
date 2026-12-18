import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

void main() {
  test('U8 debug mode exposes at least one inspector extension', () {
    final probe = ZfaXray(enabled: true);

    probe.attach(
      routeStack: const ['/home'],
      tree: 'CommerceTabShell/Home',
      store: const {'StoreProduct': 2},
    );

    expect(ZfaXray.current, same(probe));
    expect(probe.query('StoreProduct'), 2);
    expect(probe.navigate(), ['/home']);
    expect(probe.tree(), 'CommerceTabShell/Home');
    probe.dispose();
  });

  test('U9 release mode exposes none', () {
    ZfaXray.current?.dispose();
    final probe = ZfaXray(enabled: false);

    probe.attach(
      routeStack: const ['/home'],
      tree: 'CommerceTabShell/Home',
      store: const {'StoreProduct': 2},
    );

    expect(ZfaXray.current, isNull);
    expect(probe.query('StoreProduct'), isNull);
    expect(probe.navigate(), isEmpty);
    expect(probe.tree(), isNull);
  });
}
