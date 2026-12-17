import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';

void main() {
  testWidgets('mounts the scaffolded app', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    // The runner boots asynchronously, so the first frame is its loading
    // surface; settle until the booted tree is mounted.
    await tester.pumpAndSettle();
    expect(find.text('hello from zuraffa_commerce_example'), findsOneWidget);
  });
}
