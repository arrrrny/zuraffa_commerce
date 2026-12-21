import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/notifications/notification_center.dart';

import '../support/stores.dart';

void main() {
  testWidgets('a failed notification queue reports its failure', (
    tester,
  ) async {
    final center = NotificationCenter(
      inbox: FailingStore<NotificationItem>(
        adapterOn(
          registryStore([NotificationItem.descriptor]),
          NotificationItem.descriptor,
        ),
        failUpsert: true,
      ),
      onNavigate: (_) {},
    );

    await tester.pumpWidget(
      MaterialApp(home: CommerceTabShell(notificationCenter: center)),
    );
    await tester.pumpAndSettle();

    expect(find.text('disk full'), findsOneWidget);
  });
}
