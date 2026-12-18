import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// The TUI console's commands over the shared app composition.
final class ConsoleCommands {
  ConsoleCommands({
    required this.orders,
    required this.flagEnabled,
    required this.setFlag,
    required this.queueDepths,
  });

  final ZfaStoreAdapter<Order> orders;
  final bool Function(String flag) flagEnabled;
  final Future<Result<bool, AppFailure>> Function(String flag, bool enabled)
  setFlag;
  final Future<({int wal, int outbox})> Function() queueDepths;

  /// One `"<orderId> <amountMinor> <currency>"` line per stored order.
  Future<Result<List<String>, AppFailure>> listOrders() async {
    final all = await orders.readAll();
    switch (all) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        return Ok(<String>[
          for (final order in value)
            '${order.orderId} ${order.total.amountMinor} '
                '${order.total.currencyCode}',
        ]);
    }
  }

  /// Flips [flag] through the app's flag service.
  Future<Result<bool, AppFailure>> toggleFlag(String flag) =>
      setFlag(flag, !flagEnabled(flag));

  /// The WAL and outbox depths as the stores report them.
  Future<Result<({int wal, int outbox}), AppFailure>> inspectQueues() async {
    try {
      return Ok(await queueDepths());
    } on Object catch (error) {
      return Err(
        AppFailure.storage(message: 'queue depths failed: $error'),
      );
    }
  }
}
