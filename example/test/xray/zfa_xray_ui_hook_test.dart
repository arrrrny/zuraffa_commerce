import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/dynamic_ui.dart';

import 'package:zuraffa_commerce_example/src/xray/zfa_xray_ui_hook.dart';

class _FakeHandler implements ZfaXrayActionHandler {
  _FakeHandler(this._query, this._act);

  final Map<String, Object?> _query;
  final Map<String, Object?> _act;

  @override
  Map<String, Object?> query(Map<String, Object?> request) => _query;

  @override
  Future<Map<String, Object?>> act(Map<String, Object?> request) async => _act;
}

ZfaXrayNodeSnapshot _node(
  String id, {
  List<ZfaXrayNodeSnapshot> children = const <ZfaXrayNodeSnapshot>[],
}) => ZfaXrayNodeSnapshot(
  contractId: id,
  nodeType: 'test',
  visible: true,
  enabled: true,
  locale: 'en',
  textDirection: 'ltr',
  children: children,
);

void main() {
  late CommerceZfaXrayUiHook hook;

  setUp(() {
    ZfaXraySeam.reset();
    hook = CommerceZfaXrayUiHook();
  });
  tearDown(ZfaXraySeam.reset);

  test('with no mounted surface the hooks answer structured empties '
      '(issue #176 coverage)', () async {
    expect(hook.treeJson(), isEmpty);
    expect(hook.query(const <String, Object?>{'a': 1}), {
      'error': 'no zuraffa_ui surface',
    });
    expect(await hook.act(const <String, Object?>{'a': 1}), {
      'error': 'no zuraffa_ui surface',
    });
  });

  test('diffJson classifies added/removed/changed and flattens nested maps and '
      'lists (_nodes/_collect)', () {
    final before = <String, Object?>{
      'contractId': 'a',
      'v': 1,
      'child': <String, Object?>{'contractId': 'b', 'v': 2},
      'list': <Object?>[
        <String, Object?>{'contractId': 'c', 'v': 3},
      ],
    };
    final after = <String, Object?>{
      'contractId': 'a',
      'v': 2,
      'child': <String, Object?>{'contractId': 'b', 'v': 9},
      'list': <Object?>[
        <String, Object?>{'contractId': 'c', 'v': 3},
        <String, Object?>{'contractId': 'e', 'v': 5},
      ],
      'added': <String, Object?>{'contractId': 'd', 'v': 4},
    };
    final diff = hook.diffJson(before, after);
    expect(diff['added'], containsAll(<String>['d', 'e']));
    expect(diff['removed'], isEmpty);
    expect(diff['changed'], containsAll(<String>['a', 'b']));
  });

  test('diffJson reports a node that disappears in the after tree '
      '(issue #176 coverage)', () {
    final before = <String, Object?>{
      'contractId': 'a',
      'v': 1,
      'gone': <String, Object?>{'contractId': 'b', 'v': 2},
    };
    final after = <String, Object?>{'contractId': 'a', 'v': 1};
    final diff = hook.diffJson(before, after);
    expect(diff['removed'], contains('b'));
    expect(diff['added'], isEmpty);
    expect(
      diff['changed'],
      contains('a'),
    ); // 'a' subtree lost the removed 'gone' child
  });

  test('with a mounted probe it serves the live tree and delegates actions '
      '(issue #176 coverage)', () async {
    final handler = _FakeHandler(
      <String, Object?>{'query': 'ok'},
      <String, Object?>{'act': 'done'},
    );
    final snapshot = ZfaXrayTreeSnapshot.fromRoot(_node('test.root'));
    final probe = ZfaXrayProbe(
      surface: ZfaXraySurface.renderer,
      capture: () => snapshot,
      actions: handler,
    );
    ZfaXraySeam.install(probe);

    expect(hook.treeJson(), snapshot.debugJson());
    expect(hook.query(const <String, Object?>{'q': 1}), {'query': 'ok'});
    expect(await hook.act(const <String, Object?>{'a': 1}), {'act': 'done'});
  });
}
