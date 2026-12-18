import 'dart:async';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Buyer <-> support messaging over the generated [SupportMessage] entity.
final class SupportChat {
  SupportChat({required this.messages});

  final ZfaStoreAdapter<SupportMessage> messages;
  final StreamController<SupportMessage> _incoming =
      StreamController<SupportMessage>.broadcast();
  int _next = 0;

  /// Messages of [threadId], oldest first as they are sent.
  Stream<SupportMessage> messagesFor(String threadId) =>
      _incoming.stream.where((m) => m.threadId == threadId);

  Future<Result<SupportMessage, AppFailure>> send(
    String threadId,
    String body, {
    String authorRole = 'buyer',
  }) async {
    final message = SupportMessage.fromTrusted(
      threadId: threadId,
      messageId: 'm-${_next++}',
      sender: authorRole,
      body: body,
      sentAt: DateTime.now().toUtc(),
      reactions: const <String>[],
    );
    final written = await messages.upsert(message);
    switch (written) {
      case Err(:final failure):
        return Err(failure);
      case Ok():
    }
    _incoming.add(message);
    return Ok(message);
  }

  Future<Result<SupportMessage, AppFailure>> react(
    String threadId,
    String messageId,
    String emoji,
  ) async {
    final all = await messages.readAll();
    switch (all) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final matches = value.where(
          (m) => m.threadId == threadId && m.messageId == messageId,
        );
        if (matches.isEmpty) {
          return Err(
            AppFailure.notFound(
              message: 'no message $messageId in $threadId',
            ),
          );
        }
        final message = matches.first;
        if (message.reactions.contains(emoji)) return Ok(message);
        final reacted = message.copyWith(
          reactions: [...message.reactions, emoji],
        );
        final written = await messages.upsert(reacted);
        switch (written) {
          case Err(:final failure):
            return Err(failure);
          case Ok():
        }
        return Ok(reacted);
    }
  }
}
