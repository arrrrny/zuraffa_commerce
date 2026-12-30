import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// The plain-Dart-VM CLI session.
///
/// `composeTui` on Flutter binds the Flutter-coupled `ZuraffaCommerceBundle` +
/// `ZfaXray` composition (see `tui_composition_flutter.dart`); those libraries
/// cannot load on the Dart VM. This VM composition boots the same pure-Dart
/// `ZuraffaBootstrap` persistence/journal/outbox stack the bundle wires, so
/// `dart run bin/commerce_tui.dart` works with the same commands and queues.
final class TuiSession {
  TuiSession({
    required this.commands,
    required this.bootstrap,
    required this.orders,
  });

  final ConsoleCommands commands;
  final ZuraffaBootstrap bootstrap;
  final InMemoryZfaStore<Order> orders;
  final TuiProbe probe = TuiProbe();

  Future<void> dispose() async {
    await bootstrap.dispose();
  }
}

/// Analyzer-visible shape of the probe on the Dart-VM branch; the Flutter
/// composition uses the real `ZfaXray` instead.
final class TuiProbe {
  Object? query(String type) => null;
}

/// Boots the pure-Dart composition used by `dart run bin/commerce_tui.dart`.
Future<TuiSession> composeTui() async {
  final booted = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[Order.descriptor],
    modules: const <ZfaModule>[],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  final bootstrap = booted.valueOrNull;
  if (bootstrap == null) {
    throw StateError(
      'commerce composition failed to boot: ${booted.errorOrNull}',
    );
  }
  final orders = InMemoryZfaStore<Order>(
    store: bootstrap.container.requireStore(),
    descriptor: Order.descriptor,
  );
  bootstrap.container.registerStoreAdapter(orders);
  final flags = <String, bool>{'checkout_v2': false};
  final commands = ConsoleCommands(
    orders: orders,
    flagEnabled: (flag) => flags[flag] ?? false,
    setFlag: (flag, enabled) async {
      flags[flag] = enabled;
      return Ok(enabled);
    },
    queueDepths: () async => (
      wal: (await bootstrap.walJournal.readUncommitted()).length,
      outbox: (await bootstrap.outboxStorage.readPending()).length,
    ),
  );
  return TuiSession(commands: commands, bootstrap: bootstrap, orders: orders);
}
