import 'package:zuraffa_commerce/commerce.dart';

/// A WAL-backed outbox for media operations: a failed send stays pending and
/// drains on a later attempt; a successful one is committed.
final class MediaOutbox {
  MediaOutbox(this.journal);

  final ZfaWalJournal journal;

  Future<ZfaWalRecord> enqueue(
    String operation,
    Map<String, Object?> payload,
  ) => journal.appendWire(
    intentName: operation,
    wirePayload: payload,
    replaySafe: true,
  );

  /// Sends every pending operation, keeping failures for the next drain.
  Future<int> drain(Future<void> Function(ZfaWalRecord record) send) async {
    var sent = 0;
    for (final record in await journal.readUncommitted()) {
      try {
        await send(record);
      } on Object {
        continue;
      }
      await journal.markCommitted(record.recordId);
      sent++;
    }
    return sent;
  }
}
