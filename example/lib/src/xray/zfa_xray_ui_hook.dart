// App-side wiring: adapts the generated seam's ZfaXrayUiHook to zuraffa_ui's
// live UiNode surfaces (the UiScreenRenderer / ZfaContractInspectorOverlay
// probes installed into ZfaXraySeam). Not generated — app wiring only.
import 'dart:convert';

import 'package:zuraffa_ui/dynamic_ui.dart';

import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

/// Serves the generated seam's tree/diff/query/act from the live zuraffa_ui
/// capture — the highest-priority mounted probe in [ZfaXraySeam], i.e. the
/// inspector overlay when it is up, else the screen renderer beneath it.
/// When no zuraffa_ui surface is mounted the hooks answer a structured empty
/// result instead of a fake tree.
final class CommerceZfaXrayUiHook implements ZfaXrayUiHook {
  ZfaXrayProbe? get _probe => ZfaXraySeam.activeProbe;

  @override
  Map<String, Object?> treeJson() {
    final json = _probe?.treeJson();
    if (json == null) return <String, Object?>{};
    return jsonDecode(json) as Map<String, Object?>;
  }

  @override
  Map<String, Object?> diffJson(
    Map<String, Object?> before,
    Map<String, Object?> after,
  ) {
    final added = <String>[];
    final removed = <String>[];
    final changed = <String>[];
    final beforeNodes = _nodes(before);
    final afterNodes = _nodes(after);
    final beforeIds = beforeNodes.keys.toSet();
    final afterIds = afterNodes.keys.toSet();
    for (final id in afterIds.difference(beforeIds)) {
      added.add(id);
    }
    for (final id in beforeIds.difference(afterIds)) {
      removed.add(id);
    }
    for (final id in beforeIds.intersection(afterIds)) {
      if (beforeNodes[id].toString() != afterNodes[id].toString()) {
        changed.add(id);
      }
    }
    return <String, Object?>{
      'before': before,
      'after': after,
      'added': added,
      'removed': removed,
      'changed': changed,
    };
  }

  @override
  Map<String, Object?> query(Map<String, Object?> request) {
    final handler = _probe?.actionHandler;
    if (handler == null) {
      return <String, Object?>{'error': 'no zuraffa_ui surface'};
    }
    return handler.query(request);
  }

  @override
  Future<Map<String, Object?>> act(Map<String, Object?> request) async {
    final handler = _probe?.actionHandler;
    if (handler == null) {
      return <String, Object?>{'error': 'no zuraffa_ui surface'};
    }
    return handler.act(request);
  }
}

/// Flattens a captured tree into `contractId → node`.
Map<String, Object?> _nodes(Map<String, Object?> node) {
  final out = <String, Object?>{};
  _collect(node, out);
  return out;
}

void _collect(Map<String, Object?> node, Map<String, Object?> out) {
  final contractId = node['contractId'];
  if (contractId is String) out[contractId] = node;
  for (final child in node.entries) {
    final value = child.value;
    if (value is Map<String, Object?>) {
      _collect(value, out);
    } else if (value is List) {
      for (final element in value) {
        if (element is Map<String, Object?>) _collect(element, out);
      }
    }
  }
}
