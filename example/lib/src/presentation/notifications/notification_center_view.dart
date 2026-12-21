import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../domain/domain.dart';
import '../../infrastructure/notifications/notification_center.dart';

/// In-app notification center.
///
/// Lists the inbox, routes a tap through [NotificationCenter] (which navigates
/// exactly once per notification) and marks an item read on dismiss. The inbox
/// is re-read after every mutation so the list always mirrors the store.
class NotificationCenterView extends StatefulWidget {
  const NotificationCenterView({
    super.key,
    required this.center,
    required this.inbox,
  });

  final NotificationCenter center;
  final ZfaStoreAdapter<NotificationItem> inbox;

  @override
  State<NotificationCenterView> createState() => _NotificationCenterViewState();
}

class _NotificationCenterViewState extends State<NotificationCenterView> {
  List<NotificationItem> _items = const <NotificationItem>[];
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final all = await widget.inbox.readAll();
    if (!mounted) return;
    switch (all) {
      case Ok(:final value):
        setState(() {
          _items = value;
          _error = null;
        });
      case Err(:final failure):
        setState(() => _error = failure.message);
    }
  }

  Future<void> _tap(NotificationItem item) async {
    final tapped = await widget.center.tap(item.notificationId);
    if (!mounted) return;
    final failure = tapped.errorOrNull;
    if (failure != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
    await _reload();
  }

  Future<void> _dismiss(NotificationItem item) async {
    await widget.center.dismiss(item.notificationId);
    if (!mounted) return;
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      return Center(child: Text(error));
    }
    if (_items.isEmpty) {
      return const Center(child: Text('No notifications'));
    }
    return ListView(
      children: <Widget>[
        for (final item in _items)
          ListTile(
            leading: Icon(
              item.consumedAt == null
                  ? Icons.notifications
                  : Icons.notifications_off,
            ),
            title: Text(item.title),
            subtitle: Text('${item.kind} · ${item.targetRef}'),
            onTap: () => _tap(item),
            trailing: IconButton(
              tooltip: item.readAt == null ? 'Mark read' : null,
              icon: Icon(
                item.readAt == null
                    ? Icons.mark_email_read_outlined
                    : Icons.mark_email_read,
              ),
              onPressed: item.readAt == null ? () => _dismiss(item) : null,
            ),
          ),
      ],
    );
  }
}
