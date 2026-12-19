import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/session_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';
import 'package:zuraffa_commerce_example/src/presentation/account/sign_in_view.dart';

import '../../support/stores.dart';

void main() {
  ({ShopperSessionService session, TenantStore tenants}) boot() {
    final root = registryStore(<ZorphyEntityDescriptor>[
      CustomerSession.descriptor,
    ]);
    final tenants = TenantStore(root);
    return (
      session: ShopperSessionService(
        sessions: adapterOn<CustomerSession>(root, CustomerSession.descriptor),
        tenants: tenants,
      ),
      tenants: tenants,
    );
  }

  testWidgets('S1 the sign-in view shows the guest, signs in and signs out', (
    tester,
  ) async {
    final app = boot();
    var changes = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SignInView(
              session: app.session,
              tenants: app.tenants,
              onChanged: () => setState(() => changes++),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Tenant: shopper'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as cust-1'), findsOneWidget);
    expect(changes, 1);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Tenant: shopper'), findsOneWidget);
    expect(changes, 2);
  });
}
