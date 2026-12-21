import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/presentation/notifications/notification_queue_feedback.dart';

NotificationItem _item() => NotificationItem.fromTrusted(
  notificationId: 'n-1',
  kind: 'shipment',
  targetRef: 'o-1',
  title: 'Order o-1 shipped',
  createdAt: DateTime.utc(2026, 12, 21),
);

void main() {
  late BuildContext captured;

  Future<void> pumpHost(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    ),
  );

  testWidgets('an Ok queue result shows nothing', (tester) async {
    await pumpHost(tester);

    showQueueFeedback(captured, Ok<NotificationItem, AppFailure>(_item()));
    await tester.pump();

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failed queue write shows its typed message', (tester) async {
    await pumpHost(tester);

    showQueueFeedback(
      captured,
      Err<NotificationItem, AppFailure>(
        AppFailure.network(message: 'inbox unavailable'),
      ),
    );
    await tester.pump();

    expect(find.text('inbox unavailable'), findsOneWidget);
  });

  testWidgets('a failure after unmount is dropped, never thrown', (
    tester,
  ) async {
    await pumpHost(tester);
    final stale = captured;
    await tester.pumpWidget(const SizedBox());

    showQueueFeedback(
      stale,
      Err<NotificationItem, AppFailure>(
        AppFailure.network(message: 'inbox unavailable'),
      ),
    );
    await tester.pump();

    expect(stale.mounted, isFalse);
    expect(find.byType(SnackBar), findsNothing);
  });
}
