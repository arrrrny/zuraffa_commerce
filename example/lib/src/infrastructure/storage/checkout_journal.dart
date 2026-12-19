import 'package:zuraffa_commerce/commerce.dart';

/// Replays the checkout WAL exactly once.
///
/// [completed] is the idempotency record shared with the executor: an entry
/// whose side effect landed (and was recorded) is committed on replay, never
/// executed twice. The executor records completion atomically with its effect.
/// It must outlive the process for crash (restart) safety; an in-memory set
/// gives in-process resume only.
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

  /// Every record the WAL holds, committed or pending, in sequence order.
  Future<List<ZfaWalRecord>> records() => journal.readAll();

  /// The records still waiting to run, in sequence order.
  Future<List<ZfaWalRecord>> pending() => journal.readUncommitted();

  /// Commits [record] after its side effect landed.
  ///
  /// The caller adds the record to [completed] first, atomically with the
  /// effect: a crash between the two leaves a record that replays, and the
  /// completion set is what tells the replay the effect already ran.
  Future<void> commit(ZfaWalRecord record) =>
      journal.markCommitted(record.recordId);

  /// Closes the journal: every pending record is committed unrun.
  ///
  /// A cancelled checkout must never resume, so its journaled steps are
  /// retired instead of left for the next replay to execute.
  Future<void> close() async {
    for (final record in await journal.readUncommitted()) {
      await journal.markCommitted(record.recordId);
    }
  }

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
