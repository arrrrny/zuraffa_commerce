import 'package:flutter/widgets.dart' show Router;
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';

void main() {
  testWidgets('the app is mounted on a Navigator 2.0 Router', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    expect(find.byType(Router<ZfaRouteState>), findsOneWidget);
  });
}
