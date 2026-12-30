import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../domain/domain.dart';
import '../infrastructure/notifications/notification_center.dart';
import '../infrastructure/vendure/fake_catalog.dart';
import '../presentation/notifications/notification_queue_feedback.dart';

/// Demo data seeded when the shell boots: two notifications and one inspector
/// tool call, so the Dashboard's inspector feed and the notification inbox are
/// never empty on first launch.
class ShellSeeder {
  ShellSeeder({required this.center, required this.toolCalls});

  final NotificationCenter center;
  final InMemoryZfaStore<ToolCall> toolCalls;

  /// Queues the demo notifications (showing feedback on [context]) and the
  /// inspector seed.
  Future<void> seed(BuildContext context) async {
    await _queue(
      context,
      kind: 'shipment',
      targetRef: 'o-1',
      title: 'Order o-1 shipped',
    );
    await _queue(
      context,
      kind: 'backInStock',
      targetRef: FakeCatalog.products().first.sku,
      title: 'Back in stock',
    );
    toolCalls.upsert(
      ToolCall.fromTrusted(
        toolCallId: 'demo-call-1',
        agentSessionId: 'concierge-demo',
        toolName: 'cart.add',
        argumentsJson: '{"sku":"SKU-1"}',
        state: 'executed',
        outcomeJson: '{"added":true}',
      ),
    );
  }

  Future<void> _queue(
    BuildContext context, {
    required String kind,
    required String targetRef,
    required String title,
  }) async {
    final queued = await center.queue(
      kind: kind,
      targetRef: targetRef,
      title: title,
    );
    showQueueFeedback(context, queued);
  }
}
