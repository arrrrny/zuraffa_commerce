import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../domain/domain.dart';
import '../../infrastructure/notifications/notification_center.dart';

/// The notification inbox: shipment and back-in-stock alerts, each tappable
/// once and dismissable.
class NotificationCenterView extends StatelessWidget {
  const NotificationCenterView({
    super.key,
    required this.items,
    required this.onTap,
    required this.onDismiss,
  });

  final List<NotificationItem> items;
  final ValueChanged<NotificationItem> onTap;
  final ValueChanged<NotificationItem> onDismiss;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('No notifications'));
    }
    return ListView(
      children: <Widget>[
        for (final item in items)
          ListTile(
            key: ValueKey<String>('notification-${item.notificationId}'),
            leading: Icon(
              item.kind == 'shipment'
                  ? Icons.local_shipping
                  : Icons.inventory_2,
            ),
            title: Text(item.title),
            subtitle: Text(
              item.consumedAt != null
                  ? 'Opened'
                  : item.readAt != null
                  ? 'Read'
                  : 'Unread',
            ),
            onTap: () => onTap(item),
            trailing: IconButton(
              icon: const Icon(Icons.done),
              onPressed: () => onDismiss(item),
            ),
          ),
      ],
    );
  }
}

/// Hosts [NotificationCenterView] over the live center: it reloads the inbox
/// after every action and hands the resolved location to [onOpen] exactly once
/// per notification.
class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({
    super.key,
    required this.center,
    required this.onOpen,
  });

  final NotificationCenter center;
  final ValueChanged<String> onOpen;

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  List<NotificationItem> _items = const <NotificationItem>[];
  String? _error;
  final Set<String> _opening = <String>{};

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final read = await widget.center.inbox.readAll();
    if (!mounted) return;
    switch (read) {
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
    // Single-flight per notification: a rapid double tap must not run two
    // taps against the same stale item.
    if (!_opening.add(item.notificationId)) return;
    try {
      // An already-consumed item answers Ok without navigating; only a fresh
      // tap may open a route.
      final fresh = item.consumedAt == null;
      final result = await widget.center.tap(item.notificationId);
      await _reload();
      if (!mounted) return;
      switch (result) {
        case Err(:final failure):
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
        case Ok(:final value):
          if (!fresh) return;
          widget.onOpen(
            NotificationCenter.locationFor(value.kind, value.targetRef),
          );
      }
    } finally {
      _opening.remove(item.notificationId);
    }
  }

  Future<void> _dismiss(NotificationItem item) async {
    await widget.center.dismiss(item.notificationId);
    await _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: _error != null
        ? Center(child: Text(_error!))
        : NotificationCenterView(
            items: _items,
            onTap: _tap,
            onDismiss: _dismiss,
          ),
  );
}

/// The page a notification tap lands on: an order's summary or a product's
/// tile, resolved from [location] (`/orders/<id>` / `/product/<ref>`).
class NotificationTargetScreen extends StatelessWidget {
  const NotificationTargetScreen({
    super.key,
    required this.location,
    this.products = const <StoreProduct>[],
    this.onAdd,
  });

  final String location;
  final List<StoreProduct> products;
  final ValueChanged<StoreProduct>? onAdd;

  StoreProduct? get _product {
    final parts = _parts;
    if (parts.length != 2 || parts[0] != 'product') return null;
    final ref = parts[1];
    for (final product in products) {
      if (product.sku == ref || product.title == ref) return product;
    }
    return null;
  }

  List<String> get _parts =>
      location.split('/').where((part) => part.isNotEmpty).toList();

  Widget? _addAction(StoreProduct product) {
    if (onAdd == null) return null;
    return IconButton(
      icon: const Icon(Icons.add_shopping_cart),
      onPressed: () => onAdd!(product),
    );
  }

  @override
  Widget build(BuildContext context) {
    final parts = _parts;
    if (parts.length == 2 && parts[0] == 'orders') {
      return Scaffold(
        appBar: AppBar(title: Text('Order ${parts[1]}')),
        body: Center(child: Text('Order ${parts[1]} is on its way.')),
      );
    }
    final product = _product;
    if (product != null) {
      return Scaffold(
        appBar: AppBar(title: Text(product.title)),
        body: ListTile(
          title: Text(product.title),
          subtitle: Text(product.brand),
          trailing: _addAction(product),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Notification target')),
      body: Center(child: Text('No matching record for $location')),
    );
  }
}
