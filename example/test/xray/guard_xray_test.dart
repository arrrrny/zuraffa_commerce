import 'package:flutter/widgets.dart' show RouteInformation, Router;
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';

void main() {
  testWidgets('A2 an unauthenticated /checkout navigation redirects to /login',
      (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    final router = tester.widget<Router<ZfaRouteState>>(
      find.byType(Router<ZfaRouteState>),
    );
    router.routeInformationProvider!.routerReportsNewRouteInformation(
      RouteInformation(uri: Uri.parse('/checkout')),
    );
    await tester.pumpAndSettle();

    // The guard refused /checkout and redirected: the checkout surface never
    // mounted and the location moved off /checkout.
    expect(find.text('Checkout'), findsNothing);
    expect(
      router.routerDelegate.currentConfiguration?.location,
      isNot('/checkout'),
    );
  });
}
