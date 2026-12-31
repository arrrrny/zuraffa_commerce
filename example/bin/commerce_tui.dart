import 'dart:io';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';

// The Flutter composition binds ZuraffaCommerceBundle and ZfaXray (whose
// imports reach Flutter's dart:ui through the umbrella/plugin barrels), so a
// plain `dart run` cannot load it. The Dart VM CLI selects a pure-Dart
// ZuraffaBootstrap composition instead; Flutter (tests/app) keeps the bundle.
// WORKAROUND(zuraffa-purchase-flutter-barrel): https://github.com/arrrrny/zuraffa_purchase/issues/77 — .workarounds/zuraffa-purchase-flutter-barrel/workaround.md
import 'tui_composition_vm.dart'
    if (dart.library.ui) 'tui_composition_flutter.dart'
    as composition;
export 'tui_composition_vm.dart'
    if (dart.library.ui) 'tui_composition_flutter.dart'
    show TuiSession, composeTui;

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

/// Boots the selected composition and runs one CLI command.
Future<void> main(List<String> args) async {
  final session = await composition.composeTui();
  try {
    exitCode = await runCli(args, session.commands, stdout, err: stderr);
  } finally {
    await session.dispose();
  }
}
