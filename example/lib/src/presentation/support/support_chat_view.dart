import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../../infrastructure/messaging/support_chat.dart';

/// Buyer <-> support conversation over [SupportChat].
///
/// The thread is the service's stream: a message the view sends comes back
/// through [SupportChat.messagesFor] in send order, so the widget holds no
/// message state of its own beyond the initial backlog.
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
  late final StreamSubscription<SupportMessage> _subscription;
  final TextEditingController _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    _subscription = widget.chat.messagesFor(widget.threadId).listen(_onMessage);
  }

  void _onMessage(SupportMessage message) {
    if (!mounted) return;
    setState(() => _messages.add(message));
  }

  @override
  void dispose() {
    _subscription.cancel();
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty) return;
    _input.clear();
    await widget.chat.send(widget.threadId, body);
    await widget.chat.send(
      widget.threadId,
      'Thanks - looking into it now.',
      authorRole: 'support',
    );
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
