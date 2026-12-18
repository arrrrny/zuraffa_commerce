import 'package:zuraffa_commerce/commerce.dart';

/// Replays the checkout WAL exactly once.
///
/// [completed] is the idempotency record shared with the executor: an entry
/// whose side effect landed (and was recorded) is committed on replay, never
/// executed twice. The executor records completion atomically with its effect.
final class CheckoutJournal {
  CheckoutJournal({required this.journal, required this.completed});

  final ZfaWalJournal journal;
  final Set<String> completed;

  /// Journals a checkout intent as a pending WAL record.
  Future<ZfaWalRecord> enqueue(
    String intentName,
    Map<String, Object?> payload,
  ) => journal.appendWire(
    intentName: intentName,
    wirePayload: payload,
    replaySafe: true,
  );

  /// Executes every uncommitted record once and returns how many ran.
  ///
  /// A record whose completion is on record is committed without running, so
  /// a crash between the side effect and the commit marker never executes it
  /// twice.
  Future<int> replay(Future<void> Function(ZfaWalRecord record) run) async {
    var executed = 0;
    for (final record in await journal.readUncommitted()) {
      if (!completed.contains(record.recordId)) {
        await run(record);
        executed++;
      }
      await journal.markCommitted(record.recordId);
    }
    return executed;
  }
}
