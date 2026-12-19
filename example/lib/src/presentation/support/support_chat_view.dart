import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../domain/domain.dart';
import '../../infrastructure/messaging/support_chat.dart';

/// Buyer <-> support conversation over [SupportChat].
///
/// The thread is the service's stream: a message the view sends comes back
/// through [SupportChat.messagesFor] in send order. The persisted backlog is
/// read once on mount and merged with [initialMessages], so reopening the
/// route restores earlier messages too.
class SupportChatView extends StatefulWidget {
  const SupportChatView({
    super.key,
    required this.chat,
    required this.threadId,
    this.initialMessages = const <SupportMessage>[],
  });

  final SupportChat chat;
  final String threadId;

  /// Messages already in the thread before this view mounted.
  final List<SupportMessage> initialMessages;

  @override
  State<SupportChatView> createState() => _SupportChatViewState();
}

class _SupportChatViewState extends State<SupportChatView> {
  late final List<SupportMessage> _messages = <SupportMessage>[
    ...widget.initialMessages,
  ];
  StreamSubscription<SupportMessage>? _subscription;
  final TextEditingController _input = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _openThread();
  }

  /// Seeds the thread from the persisted store, then follows live messages.
  ///
  /// [SupportChat.messagesFor] only replays what is sent while subscribed, so
  /// without the backlog a reopened thread would show just the welcome again.
  Future<void> _openThread() async {
    final persisted = await widget.chat.messages.readAll();
    if (!mounted) return;
    switch (persisted) {
      case Ok(:final value):
        setState(() {
          final byId = <String, SupportMessage>{
            for (final message in _messages) message.messageId: message,
            for (final message in value)
              if (message.threadId == widget.threadId)
                message.messageId: message,
          };
          _messages
            ..clear()
            ..addAll(
              byId.values.toList()
                ..sort((a, b) => a.sentAt.compareTo(b.sentAt)),
            );
        });
      case Err(:final failure):
        _report(failure);
    }
    _subscription = widget.chat.messagesFor(widget.threadId).listen(_onMessage);
  }

  void _onMessage(SupportMessage message) {
    if (!mounted) return;
    setState(() => _messages.add(message));
  }

  void _report(AppFailure failure) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(failure.message)));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    _sending = true;
    try {
      final sent = await widget.chat.send(widget.threadId, body);
      final failure = sent.errorOrNull;
      if (failure != null) {
        // Keep the draft: on a failed write the buyer's text is the only copy.
        _report(failure);
        return;
      }
      _input.clear();
      await widget.chat.send(
        widget.threadId,
        'Thanks - looking into it now.',
        authorRole: 'support',
      );
    } finally {
      _sending = false;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Support')),
    body: Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            children: <Widget>[
              for (final message in _messages)
                ListTile(
                  title: Text(message.body),
                  subtitle: Text(message.sender),
                  trailing: message.reactions.isEmpty
                      ? null
                      : Text(message.reactions.join(' ')),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _input,
                  decoration: const InputDecoration(
                    hintText: 'Message support',
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.send), onPressed: _send),
            ],
          ),
        ),
      ],
    ),
  );
}
