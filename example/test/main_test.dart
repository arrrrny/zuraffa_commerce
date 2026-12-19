import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/main.dart' as entry;

void main() {
  testWidgets('the entrypoint mounts the app', (tester) async {
    entry.main();
    await tester.pump();

    expect(find.byType(ZuraffaCommerceExampleApp), findsOneWidget);
  });
}
