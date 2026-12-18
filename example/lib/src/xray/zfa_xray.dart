import 'package:flutter/foundation.dart';

/// The commerce X-Ray probe: a debug/profile-only inspector registry.
///
/// In release builds [enabled] is false, [attach] registers nothing, and the
/// extensions are dead code that tree-shaking removes (`ZFA020`). The probe is
/// the test seam behind `ext.zuraffa.*` assertions: route stack, UI tree and
/// store snapshot are read back through it.
final class ZfaXray {
  ZfaXray({bool? enabled}) : _enabled = enabled ?? (kDebugMode || kProfileMode);

  /// The attached probe, or `null` in release builds and before composition.
  static ZfaXray? current;

  final bool _enabled;
  final List<String> _routes = <String>[];
  final Map<String, Object?> _store = <String, Object?>{};
  Object? _tree;

  /// Whether this probe records anything (false in release builds).
  bool get enabled => _enabled;

  /// The current route stack, newest last.
  List<String> get routeStack => List<String>.unmodifiable(_routes);

  /// The mounted UI tree snapshot, if any.
  Object? get uiTree => _tree;

  /// The store snapshot by entity type.
  Map<String, Object?> get storeSnapshot =>
      Map<String, Object?>.unmodifiable(_store);

  /// Registers the app state after composition; a no-op when disabled.
  void attach({
    required List<String> routeStack,
    required Object? tree,
    required Map<String, Object?> store,
  }) {
    if (!_enabled) return;
    current = this;
    _routes
      ..clear()
      ..addAll(routeStack);
    _tree = tree;
    _store
      ..clear()
      ..addAll(store);
  }

  /// Unregisters everything; idempotent.
  void dispose() {
    if (identical(current, this)) current = null;
    _routes.clear();
    _tree = null;
    _store.clear();
  }
}

/// `ext.zuraffa.*`-style read extensions over the probe.
extension ZfaXrayCommerceExtensions on ZfaXray {
  /// The store snapshot for [type], or null when unregistered/disabled.
  Object? query(String type) => storeSnapshot[type];

  /// The route stack as the navigation extension reports it.
  List<String> navigate() => routeStack;

  /// The mounted UI tree as the tree extension reports it.
  Object? tree() => uiTree;
}
