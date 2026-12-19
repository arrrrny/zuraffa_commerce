import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/inspector.dart';
import 'package:zuraffa_commerce_example/src/application/operations/dashboard_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/presentation/dashboard/dashboard_view.dart';

import '../../support/stores.dart';

void main() {
  testWidgets('S4 the dashboard renders the snapshot, toggles a flag and '
      'lists the inspector entries', (tester) async {
    final flags = <String, bool>{'checkout_v2': false};
    final dashboard = DashboardService(
      trackedFlags: flags.keys.toList(),
      flagEnabled: (flag) => flags[flag] ?? false,
      setFlag: (flag, enabled) async {
        flags[flag] = enabled;
        return Ok<bool, AppFailure>(enabled);
      },
      versionGate: () => 'allowed',
      breakerState: () => 'closed',
      connectivity: () => 'online',
      walPending: () => 0,
      outboxPending: () => 0,
      clock: () => DateTime.utc(2026, 12, 19),
    );
    final root = registryStore(<ZorphyEntityDescriptor>[ToolCall.descriptor]);
    final calls = adapterOn<ToolCall>(root, ToolCall.descriptor);
    await calls.upsert(
      ToolCall.fromTrusted(
        toolCallId: 'call-1',
        agentSessionId: 'session-1',
        toolName: 'cart.add',
        argumentsJson: '{"sku":"SKU-1"}',
        state: 'executed',
        outcomeJson: '{"added":true}',
      ),
    );
    final inspector = AgentInspector(toolCalls: calls);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardView(dashboard: dashboard, inspector: inspector),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('gate allowed'), findsOneWidget);
    expect(find.textContaining('WAL 0'), findsOneWidget);
    expect(find.text('checkout_v2'), findsOneWidget);
    expect(find.textContaining('cart.add'), findsOneWidget);
    expect(find.textContaining('added'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(flags['checkout_v2'], isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });
}
