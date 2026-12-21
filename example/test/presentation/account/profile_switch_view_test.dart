import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/profile_switch_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';
import 'package:zuraffa_commerce_example/src/presentation/account/profile_switch_view.dart';

import '../../support/stores.dart';

void main() {
  ProfileTenant tenant(String id) => ProfileTenant.fromTrusted(
    tenantId: id,
    displayName: id == 'admin' ? 'Store Admin' : 'Shopper',
    storeNamespace: id,
    role: id == 'admin' ? 'storeAdmin' : 'shopper',
  );

  testWidgets('S3 the switcher activates a tenant and emits one event', (
    tester,
  ) async {
    final tenants = TenantStore(registryStore(<ZorphyEntityDescriptor>[]));
    final profiles = ProfileSwitchService(
      tenants: tenants,
      profiles: <ProfileTenant>[tenant('shopper'), tenant('admin')],
    );
    final events = <String>[];
    final sub = profiles
        .changes(ZfaContext.root())
        .listen((t) => events.add(t.valueOrNull!.tenantId));
    addTearDown(() => profiles.dispose(ZfaContext.root()));
    addTearDown(sub.cancel);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileSwitchView(
            profiles: profiles,
            available: <ProfileTenant>[tenant('shopper'), tenant('admin')],
            onChanged: () {},
          ),
        ),
      ),
    );

    expect(find.text('Shopper'), findsOneWidget);
    expect(find.text('Store Admin'), findsOneWidget);

    await tester.tap(find.text('Store Admin'));
    await tester.pumpAndSettle();
    await tester.pump();

    expect(tenants.activeTenantId, 'admin');
    expect(events, <String>['admin']);

    // Re-selecting the active tenant is a service no-op: no second event.
    await tester.tap(find.text('Store Admin'));
    await tester.pumpAndSettle();
    await tester.pump();

    expect(events, <String>['admin']);
  });

  testWidgets('S3b an unknown tenant surfaces the typed failure', (
    tester,
  ) async {
    final tenants = TenantStore(registryStore(<ZorphyEntityDescriptor>[]));
    final profiles = ProfileSwitchService(
      tenants: tenants,
      profiles: <ProfileTenant>[tenant('shopper')],
    );
    addTearDown(() => profiles.dispose(ZfaContext.root()));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileSwitchView(
            profiles: profiles,
            available: <ProfileTenant>[tenant('ghost')],
            onChanged: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Shopper'));
    await tester.pumpAndSettle();

    expect(find.textContaining('unknown tenant: ghost'), findsOneWidget);
    expect(tenants.activeTenantId, 'shopper');
  });
}
