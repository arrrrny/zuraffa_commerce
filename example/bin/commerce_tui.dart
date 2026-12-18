import 'dart:io';

import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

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

/// The demo composition: one in-memory store shared by the console's
/// commands (the app wires the same services).
Future<void> main(List<String> args) async {
  final store = ZfaStore(registry: ZfaTypeRegistry([Order.descriptor]));
  final flags = <String, bool>{'checkout_v2': false};
  final commands = ConsoleCommands(
    orders: InMemoryZfaStore<Order>(
      store: store,
      descriptor: Order.descriptor,
    ),
    flagEnabled: (flag) => flags[flag] ?? false,
    setFlag: (flag, enabled) async {
      flags[flag] = enabled;
      return Ok(enabled);
    },
    queueDepths: () async => (wal: 0, outbox: 0),
  );
  exitCode = await runCli(args, commands, stdout, err: stderr);
}
