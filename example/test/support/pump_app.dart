import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce_example/app.dart';

/// Boots the example app and settles its first frame.
///
/// The commerce bundle starts a file-backed session module, and real file I/O
/// never completes inside the fake-async zone a widget test runs in. Hand the
/// real event loop short slices until the bootstrap future resolves, then
/// pump the settled tree. The app boots on an in-memory persistence override
/// (the fake-async zone cannot complete the file-backed sqlite bootstrap —
/// `SqliteDurableStorage.open` always creates/locks a file); the real file
/// default is covered by the storage tests and the app default.
Future<void> pumpExampleApp(WidgetTester tester, {Key? key}) async {
  await tester.pumpWidget(
    ZuraffaCommerceExampleApp(
      key: key,
      persistence: const InMemoryPersistenceDescriptor(),
    ),
  );
  for (var i = 0; i < 100; i++) {
    if (find.byType(CommerceTabShell).evaluate().isNotEmpty) break;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  expect(find.byType(CommerceTabShell), findsOneWidget);
  await tester.pumpAndSettle();
}
