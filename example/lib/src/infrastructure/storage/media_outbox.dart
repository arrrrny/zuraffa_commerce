import 'package:zuraffa_commerce/commerce.dart';

/// The outcome of one [MediaOutbox.drain]: how many operations committed and
/// the last failure that kept a record pending.
typedef MediaDrainReport = ({int sent, AppFailure? lastFailure});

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
  ///
  /// The last send error is preserved as a typed [AppFailure] in the report,
  /// so a permanently failing operation is visible to outbox health instead
  /// of retrying silently.
  Future<MediaDrainReport> drain(
    Future<void> Function(ZfaWalRecord record) send,
  ) async {
    var sent = 0;
    AppFailure? lastFailure;
    for (final record in await journal.readUncommitted()) {
      try {
        await send(record);
      } on Object catch (error) {
        lastFailure = AppFailure.storage(
          message: 'media op ${record.recordId} failed: $error',
          code: 'media_outbox_failed',
        );
        continue;
      }
      await journal.markCommitted(record.recordId);
      sent++;
    }
    return (sent: sent, lastFailure: lastFailure);
  }
}
