import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

import '../support/pump_app.dart';

/// A notification inbox whose write always fails, so the shell's queue error
/// path is reachable.
final class _FailingNotificationInbox
    implements ZfaStoreAdapter<NotificationItem> {
  @override
  Future<Result<NotificationItem, AppFailure>> upsert(
    NotificationItem entity,
  ) async => Err(AppFailure.storage(message: 'notification store down'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('the app root mounts under an explicit key', (tester) async {
    final key = UniqueKey();
    await pumpExampleApp(tester, key: key);

    expect(find.byKey(key), findsOneWidget);
  });

  testWidgets('a failed notification queue is reported as its typed message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CommerceTabShell(notificationInbox: _FailingNotificationInbox()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('notification store down'), findsWidgets);
  });
}
