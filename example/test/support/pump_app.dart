import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';

/// Boots the example app and settles its first frame.
///
/// The commerce bundle starts a file-backed session module, and real file I/O
/// never completes inside the fake-async zone a widget test runs in. Hand the
/// real event loop short slices until the bootstrap future resolves, then
/// pump the settled tree.
Future<void> pumpExampleApp(WidgetTester tester, {Key? key}) async {
  await tester.pumpWidget(ZuraffaCommerceExampleApp(key: key));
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
