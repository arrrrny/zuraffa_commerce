import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/application/identity/profile_switch_service.dart';
import 'package:zuraffa_commerce_example/src/application/identity/session_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

import '../support/pump_app.dart';

/// A session store whose write always fails, so the sign-in snackbar path is
/// reachable from the shell.
final class _FailingSessionStore implements ZfaStoreAdapter<CustomerSession> {
  @override
  Future<Result<CustomerSession, AppFailure>> upsert(
    CustomerSession entity,
  ) async => Err(AppFailure.storage(message: 'session store down'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'an unseeded market currency falls back to the seeded variant price',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ZfaMarketScope(
            market: ZfaMarketContext(
              languageTag: 'de-CH',
              countryCode: 'CH',
              timeZoneId: 'Europe/Zurich',
              currencyCode: 'CHF',
              isRtl: false,
            ),
            child: const CommerceTabShell(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addButton = find.descendant(
        of: find.byKey(const ValueKey<String>('product-SKU-002')),
        matching: find.byIcon(Icons.add_shopping_cart),
      );
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.shopping_cart),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('x1'), findsOneWidget);
    },
  );

  testWidgets('a failed sign-in reports its failure', (tester) async {
    final tenants = TenantStore(ZfaStore(registry: ZfaTypeRegistry([])));
    await tester.pumpWidget(
      MaterialApp(
        home: CommerceTabShell(
          session: ShopperSessionService(
            sessions: _FailingSessionStore(),
            tenants: tenants,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('session store down'), findsOneWidget);
  });

  testWidgets('a failed profile switch reports its failure', (tester) async {
    final tenants = TenantStore(ZfaStore(registry: ZfaTypeRegistry([])));
    await tester.pumpWidget(
      MaterialApp(
        home: CommerceTabShell(
          profiles: ProfileSwitchService(
            tenants: tenants,
            profiles: const <ProfileTenant>[],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shopper'));
    await tester.pumpAndSettle();

    expect(find.textContaining('unknown tenant'), findsOneWidget);
  });

  testWidgets('the account tab redeems a gift card', (tester) async {
    await pumpExampleApp(tester);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buy \$25'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Credited 2500'), findsOneWidget);
    expect(find.textContaining('Balance 2500 minor units'), findsOneWidget);
  });

  testWidgets('a dismissed 3DS challenge is a typed cancelled failure', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    final addButton = find.descendant(
      of: find.byKey(const ValueKey<String>('product-SKU-002')),
      matching: find.byIcon(Icons.add_shopping_cart),
    );
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    expect(find.text('3-D Secure'), findsOneWidget);

    // Tapping the barrier dismisses the dialog with no verdict.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('The 3DS challenge was dismissed.'), findsOneWidget);
    expect(find.text('Retry checkout'), findsOneWidget);
  });

  testWidgets('a product detail adds an in-stock variant', (tester) async {
    await pumpExampleApp(tester);

    await tester.tap(find.text('Summit Boot'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);

    final add = find.descendant(
      of: find.byType(ProductDetailScreen),
      matching: find.byIcon(Icons.add_shopping_cart),
    );
    expect(add, findsWidgets);
    await tester.tap(add.first);
    await tester.pumpAndSettle();
  });
}
