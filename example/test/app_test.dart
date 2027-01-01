import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/application/identity/profile_switch_service.dart';
import 'package:zuraffa_commerce_example/src/application/identity/session_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

import 'support/pump_app.dart';

/// Boots [CommerceTabShell] under a market scope above the Navigator (as the
/// example app does): the shell builds all its own services, so a test gets
/// the same tree without the bootstrap.
Future<void> pumpShell(
  WidgetTester tester, {
  ZfaMarketContext? market,
  ProfileSwitchService? profiles,
  ShopperSessionService? session,
}) async {
  await tester.pumpWidget(
    _ShellHarness(
      market: market ?? FakeCatalog.marketContexts().first,
      profiles: profiles,
      session: session,
    ),
  );
  await tester.pumpAndSettle();
}

class _ShellHarness extends StatefulWidget {
  const _ShellHarness({required this.market, this.profiles, this.session});

  final ZfaMarketContext market;
  final ProfileSwitchService? profiles;
  final ShopperSessionService? session;

  @override
  State<_ShellHarness> createState() => _ShellHarnessState();
}

class _ShellHarnessState extends State<_ShellHarness> {
  late ZfaMarketContext _market = widget.market;

  @override
  Widget build(BuildContext context) => ZfaMarketScope(
    market: _market,
    child: Directionality(
      textDirection: _market.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: CommerceTabShell(
        profiles: widget.profiles,
        session: widget.session,
        onMarketChanged: (market) => setState(() => _market = market),
      ),
    ),
  );
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder addButton(String sku) => find.descendant(
  of: find.byKey(ValueKey<String>('product-$sku')),
  matching: find.byIcon(Icons.add_shopping_cart),
);

void main() {
  testWidgets('the composition root unwraps a live monetization service', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    await tester.tap(find.text('Account').last);
    await tester.pumpAndSettle();

    // The gift-card balance reads the service the demo composition unwraps:
    // an Err at the root would have thrown while this tab built.
    expect(tester.takeException(), isNull);
    expect(find.text('Gift card'), findsOneWidget);
    expect(find.text('Balance 0 minor units'), findsOneWidget);
  });

  testWidgets('home: collection filter, wishlist toggle and stock guard', (
    tester,
  ) async {
    await pumpShell(tester);

    // All six seeded products start visible; the All chip is selected.
    expect(find.text('Alpine Jacket'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'All'))
          .selected,
      isTrue,
    );

    // A collection chip narrows the catalog to that collection's keys.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Shoes'));
    await tester.pumpAndSettle();
    expect(find.text('Trail Runner'), findsOneWidget);
    expect(find.text('Alpine Jacket'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Alpine Jacket'), findsOneWidget);

    // The wishlist heart reflects the composite (sellerId, sku) identity.
    final tile = find.byKey(const ValueKey<String>('product-SKU-002'));
    expect(
      find.descendant(of: tile, matching: find.byIcon(Icons.favorite_border)),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: tile, matching: find.byIcon(Icons.favorite_border)),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: tile, matching: find.byIcon(Icons.favorite)),
      findsOneWidget,
    );

    // SKU-001 is sold out: adding it leaves the cart empty.
    await tester.tap(addButton('SKU-001'));
    await tester.pumpAndSettle();
    await openTab(tester, 'Cart');
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('cart: add twice increments, tap decrements, tap removes', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(addButton('SKU-002'));
    await tester.pumpAndSettle();
    await tester.tap(addButton('SKU-002'));
    await tester.pumpAndSettle();

    await openTab(tester, 'Cart');
    expect(find.text('SKU-002-USD'), findsOneWidget);
    expect(find.text('x2'), findsOneWidget);
    expect(find.text('Total: 25998 USD'), findsOneWidget);

    await tester.tap(find.text('SKU-002-USD'));
    await tester.pumpAndSettle();
    expect(find.text('x1'), findsOneWidget);

    await tester.tap(find.text('SKU-002-USD'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('tabs: navigation bar and digit shortcuts, guarded in a field', (
    tester,
  ) async {
    await pumpShell(tester);

    // Home is the first body: the catalog list is present.
    expect(find.text('Trail Runner'), findsOneWidget);

    // Digit shortcuts select the tabs by position.
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget); // Search

    await tester.sendKeyEvent(LogicalKeyboardKey.digit5);
    await tester.pumpAndSettle();
    expect(find.text('Gift card'), findsOneWidget); // Account

    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget); // Cart

    await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
    await tester.pumpAndSettle();
    expect(find.text('checkout_v2'), findsOneWidget); // Dashboard

    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.pumpAndSettle();
    expect(find.text('Trail Runner'), findsOneWidget); // Home again

    // A focused editable field owns digit keys: the tab does not switch.
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('dashboard: snapshot, inspector, flag toggle and stock nudger', (
    tester,
  ) async {
    await pumpShell(tester);
    await openTab(tester, 'Dashboard');

    expect(find.text('gate allowed · breaker closed · online'), findsOneWidget);
    expect(find.text('WAL 0 · outbox 0'), findsOneWidget);
    expect(find.textContaining('demo data'), findsNothing);
    expect(
      find.text('cart.add executed {"sku":"SKU-1"} -> {"added":true}'),
      findsOneWidget,
    );
    expect(find.text('Merchant gallery'), findsOneWidget);

    final flag = find.widgetWithText(SwitchListTile, 'checkout_v2');
    expect(tester.widget<SwitchListTile>(flag).value, isFalse);
    await tester.tap(flag);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(flag).value, isTrue);

    expect(find.text('SKU-001-USD: 0'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_box).first);
    await tester.pumpAndSettle();
    expect(find.text('SKU-001-USD: 1'), findsOneWidget);
  });

  testWidgets('account: session, profile switch, permission and gift card', (
    tester,
  ) async {
    await pumpShell(tester);
    await openTab(tester, 'Account');

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Tenant: shopper'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Signed in as cust-1'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Guest'), findsOneWidget);

    // The profile chip switches the active tenant and repaints selected.
    await tester.tap(find.text('Store Admin'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Store Admin'))
          .selected,
      isTrue,
    );

    // The camera permission answers through the snackbar.
    await tester.tap(find.byIcon(Icons.camera_alt));
    await tester.pumpAndSettle();
    expect(find.text('granted'), findsOneWidget);
    // Let the snackbar expire so the next one is not queued behind it.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // The gift card credits the mock store exactly once.
    expect(find.text('Balance 0 minor units'), findsOneWidget);
    await tester.ensureVisible(find.text('Buy \$25'));
    await tester.tap(find.text('Buy \$25'));
    await tester.pumpAndSettle();
    expect(find.text('Credited 2500'), findsOneWidget);
    expect(find.text('Balance 2500 minor units'), findsOneWidget);
  });

  testWidgets('market: the account dropdown reaches the app-wide scope', (
    tester,
  ) async {
    await pumpShell(tester);
    await openTab(tester, 'Account');

    final dropdown = find.byType(DropdownButton<String>);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('AED · AE (RTL)').hitTestable().last);
    await tester.pumpAndSettle();

    final market = ZfaMarketScope.maybeOf(tester.element(dropdown))!;
    expect(market.countryCode, 'AE');
    expect(market.currencyCode, 'AED');
  });

  testWidgets('notifications open their target; support chat sends', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.byIcon(Icons.notifications));
    await tester.pumpAndSettle();
    expect(find.text('Order o-1 shipped'), findsOneWidget);
    expect(find.text('Back in stock'), findsOneWidget);

    await tester.tap(find.text('Order o-1 shipped'));
    await tester.pumpAndSettle();
    expect(find.text('Order o-1 is on its way.'), findsOneWidget);

    // Back to the shell: the target screen sits on top of the center.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.support_agent));
    await tester.pumpAndSettle();
    expect(find.text('Hi! How can we help with your order?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Where is my order?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(find.text('Where is my order?'), findsOneWidget);
    expect(find.text('Thanks - looking into it now.'), findsOneWidget);
  });

  testWidgets('checkout: dismiss keeps the session, retry places one order', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(addButton('SKU-002'));
    await tester.pumpAndSettle();
    await openTab(tester, 'Cart');

    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    expect(find.text('3-D Secure'), findsOneWidget);

    // Dismiss the challenge: the checkout answers Err and stays open.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('The 3DS challenge was dismissed.'), findsOneWidget);
    expect(find.text('Checkout: payment · WAL-backed'), findsOneWidget);

    // Retry resumes the same checkout and places its order.
    await tester.tap(find.text('Retry checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last order: order-co-1'), findsOneWidget);
    expect(find.text('Your cart is empty'), findsOneWidget);

    // Cancel clears a live session: the begin button comes back.
    await openTab(tester, 'Home');
    await tester.tap(addButton('SKU-002'));
    await tester.pumpAndSettle();
    await openTab(tester, 'Cart');
    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Begin checkout'), findsOneWidget);
  });

  testWidgets('product detail: variants, stock badges and market prices', (
    tester,
  ) async {
    await pumpShell(
      tester,
      market: FakeCatalog.marketContexts().firstWhere(
        (market) => market.countryCode == 'AE',
      ),
    );

    await tester.tap(find.text('Summit Boot').first);
    await tester.pumpAndSettle();

    // One tile per seeded currency for this product only.
    for (final currency in FakeCatalog.priceMinorByCurrency.keys) {
      expect(
        find.byKey(ValueKey<String>('variant-SKU-002-$currency')),
        findsOneWidget,
      );
    }
    expect(
      find.byKey(const ValueKey<String>('variant-SKU-001-USD')),
      findsNothing,
    );

    // The RTL market formats the currency token first.
    expect(find.text('AED 479.99'), findsNWidgets(6));
    // Every Summit Boot variant is in stock, so each tile carries the badge.
    expect(find.text('12 in stock'), findsNWidgets(6));
  });

  testWidgets('the X-Ray seam reports the active tab route and tree', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    var described = jsonDecode(zfaXrayDescribeJson()) as Map<String, Object?>;
    expect(described['route'], '/home');
    var tree = jsonDecode(zfaXrayTreeJson('{}')) as Map<String, Object?>;
    expect((tree['tree'] as Map<String, Object?>)['root'], isNotNull);

    await openTab(tester, 'Search');
    described = jsonDecode(zfaXrayDescribeJson()) as Map<String, Object?>;
    expect(described['route'], '/search');
    tree = jsonDecode(zfaXrayTreeJson('{}')) as Map<String, Object?>;
    expect((tree['tree'] as Map<String, Object?>)['root'], isNotNull);
  });

  testWidgets('a failed sign-in reports through the snackbar', (tester) async {
    final empty = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[]),
    );
    // A disposed store refuses every mutation: the sign-in write answers Err.
    empty.dispose();
    final session = ShopperSessionService(
      sessions: InMemoryZfaStore<CustomerSession>(
        store: empty,
        descriptor: CustomerSession.descriptor,
      ),
      tenants: TenantStore(empty),
    );
    await pumpShell(tester, session: session);
    await openTab(tester, 'Account');

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('upsert failed'), findsOneWidget);
  });

  testWidgets('a refused profile switch reports through the snackbar', (
    tester,
  ) async {
    final profiles = ProfileSwitchService(
      tenants: TenantStore(ZfaStore(registry: ZfaTypeRegistry([]))),
      profiles: <ProfileTenant>[
        ProfileTenant.fromTrusted(
          tenantId: 'shopper',
          displayName: 'Shopper',
          storeNamespace: 'shopper',
          role: 'shopper',
        ),
      ],
    );
    await pumpShell(tester, profiles: profiles);
    await openTab(tester, 'Account');

    await tester.tap(find.text('Store Admin'));
    await tester.pumpAndSettle();
    expect(find.textContaining('unknown tenant: admin'), findsOneWidget);
  });

  testWidgets('an injected profile service stays owned by its caller', (
    tester,
  ) async {
    final profiles = ProfileSwitchService(
      tenants: TenantStore(ZfaStore(registry: ZfaTypeRegistry([]))),
      profiles: <ProfileTenant>[
        ProfileTenant.fromTrusted(
          tenantId: 'shopper',
          displayName: 'Shopper',
          storeNamespace: 'shopper',
          role: 'shopper',
        ),
      ],
    );
    var closed = false;
    profiles
        .changes(ZfaContext.root())
        .listen((_) {}, onDone: () => closed = true);

    await pumpShell(tester, profiles: profiles);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    // The shell disposes only the service it created itself.
    expect(closed, isFalse);
  });
}
