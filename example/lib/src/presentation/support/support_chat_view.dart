import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';

/// Buyer <-> support conversation over the generated SupportMessage entity.
class SupportChatView extends StatefulWidget {
  const SupportChatView({super.key});

  @override
  State<SupportChatView> createState() => _SupportChatViewState();
}

class _SupportChatViewState extends State<SupportChatView> {
  static final DateTime _at = DateTime.utc(2026, 12, 17, 12);

  final List<SupportMessage> _messages = <SupportMessage>[
    SupportMessage.fromTrusted(
      threadId: 'thread-1',
      messageId: 'msg-0',
      sender: 'support',
      body: 'Hi! How can we help with your order?',
      sentAt: _at,
      reactions: const <String>[],
    ),
  ];
  final TextEditingController _input = TextEditingController();
  int _next = 1;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final body = _input.text.trim();
    if (body.isEmpty) return;
    setState(() {
      _messages
        ..add(
          SupportMessage.fromTrusted(
            threadId: 'thread-1',
            messageId: 'msg-${_next++}',
            sender: 'buyer',
            body: body,
            sentAt: _at,
            reactions: const <String>[],
          ),
        )
        ..add(
          SupportMessage.fromTrusted(
            threadId: 'thread-1',
            messageId: 'msg-${_next++}',
            sender: 'support',
            body: 'Thanks - looking into it now.',
            sentAt: _at,
            reactions: const <String>[],
          ),
        );
    });
    _input.clear();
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
