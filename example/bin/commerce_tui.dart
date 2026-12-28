import 'dart:io';

import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';
import 'package:zuraffa_commerce_example/src/app/zuraffa_commerce_example_bootstrap.dart';

/// Runs one console command and returns the process exit code
/// (0 success, 2 typed command failure).
Future<int> runCli(
  List<String> args,
  ConsoleCommands commands,
  StringSink out, {
  StringSink? err,
}) async {
  final errors = err ?? out;
  switch (args) {
    case ['orders']:
      final listed = await commands.listOrders();
      switch (listed) {
        case Ok(:final value):
          value.forEach(out.writeln);
          return 0;
        case Err(:final failure):
          errors.writeln(failure.message);
          return 2;
      }
    case ['flags', 'toggle', final flag]:
      final toggled = await commands.toggleFlag(flag);
      switch (toggled) {
        case Ok(:final value):
          out.writeln('$flag=$value');
          return 0;
        case Err(:final failure):
          errors.writeln(failure.message);
          return 2;
      }
    case ['queues']:
      final depths = await commands.inspectQueues();
      switch (depths) {
        case Ok(:final value):
          out.writeln('wal=${value.wal} outbox=${value.outbox}');
          return 0;
        case Err(:final failure):
          errors.writeln(failure.message);
          return 2;
      }
    default:
      errors.writeln(
        'usage: commerce_tui (orders | flags toggle <flag> | queues)',
      );
      return 64;
  }
}

/// The live CLI session over the example's real composition.
///
/// Binds to the exact same `ZuraffaCommerceBundle` / `ZuraffaBootstrap`
/// composition root the UI boots (in-memory persistence), reads orders from
/// the shared container store, and reports journal/outbox depths from the
/// bootstrap's live `ZfaWalJournal` / `ZfaOutboxStorage` — not a demo
/// stand-in. The X-Ray probe is attached so the same `ZfaXray` API the UI
/// uses backs the session.
final class TuiSession {
  TuiSession({
    required this.commands,
    required this.bootstrap,
    required this.probe,
    required this.orders,
  });

  final ConsoleCommands commands;
  final ZuraffaBootstrap bootstrap;
  final ZfaXray probe;
  final InMemoryZfaStore<Order> orders;

  Future<void> dispose() async {
    probe.dispose();
    await bootstrap.dispose();
  }
}

/// Boots the shared commerce composition and wires the console over it.
Future<TuiSession> composeTui() async {
  final booted = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[Order.descriptor],
    modules: <ZfaModule>[
      ZuraffaCommerceBundle(config: ZuraffaCommerceConfig()),
    ],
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
  final probe = ZfaXray()
    ..attach(
      routeStack: const <String>['commerce_tui'],
      tree: null,
      store: <String, Object?>{'orders': orders},
    );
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
  return TuiSession(
    commands: commands,
    bootstrap: bootstrap,
    probe: probe,
    orders: orders,
  );
}

Future<void> main(List<String> args) async {
  final session = await composeTui();
  try {
    exitCode = await runCli(args, session.commands, stdout, err: stderr);
  } finally {
    await session.dispose();
  }
}
