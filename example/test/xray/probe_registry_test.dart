import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

void main() {
  const routes = <String>['/home'];
  const tree = 'UiNode(home)';
  const store = <String, Object?>{'Cart': 'empty'};

  test('release mode registers nothing (ZFA020)', () {
    final probe = ZfaXray(enabled: false);

    probe.attach(routeStack: routes, tree: tree, store: store);

    expect(probe.enabled, isFalse);
    expect(probe.routeStack, isEmpty);
    expect(probe.uiTree, isNull);
    expect(probe.storeSnapshot, isEmpty);
    expect(probe.query('Cart'), isNull);
  });

  test('debug mode exposes route, tree and store after composition', () {
    final probe = ZfaXray(enabled: true);

    // Nothing is registered before the app boots.
    expect(probe.routeStack, isEmpty);
    expect(probe.uiTree, isNull);

    probe.attach(routeStack: routes, tree: tree, store: store);

    expect(probe.enabled, isTrue);
    expect(probe.routeStack, <String>['/home']);
    expect(probe.uiTree, 'UiNode(home)');
    expect(probe.query('Cart'), 'empty');
    expect(probe.query('Order'), isNull);
  });

  test('dispose unregisters every extension', () {
    final probe = ZfaXray(enabled: true)
      ..attach(routeStack: routes, tree: tree, store: store);

    probe.dispose();

    expect(probe.routeStack, isEmpty);
    expect(probe.uiTree, isNull);
    expect(probe.storeSnapshot, isEmpty);
    expect(probe.query('Cart'), isNull);
  });

  test('U44 the extension readers mirror the probe', () {
    final probe = ZfaXray(enabled: true)
      ..attach(routeStack: routes, tree: tree, store: store);

    expect(probe.navigate(), routes);
    expect(probe.tree(), tree);

    probe.dispose();
  });
}
