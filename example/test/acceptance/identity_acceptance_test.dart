import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/permissions/permission_gateway.dart';

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.pumpWidget(const ZuraffaCommerceExampleApp());
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

final class _DeniedDialogs implements PermissionRequestPort {
  const _DeniedDialogs();

  @override
  Future<String> request(String capability) async => 'denied';
}

void main() {
  testWidgets('A1-A4 signing in and out from the account tab', (tester) async {
    await _openTab(tester, 'Account');

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Tenant: shopper'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as cust-1'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Guest'), findsOneWidget);
  });

  testWidgets('A5-A7 switching profiles swaps the active tenant', (
    tester,
  ) async {
    await _openTab(tester, 'Account');

    await tester.tap(find.text('Store Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Tenant: admin'), findsOneWidget);

    await tester.tap(find.text('Shopper'));
    await tester.pumpAndSettle();
    expect(find.text('Tenant: shopper'), findsOneWidget);
  });

  testWidgets('A17-A19 the dashboard shows the snapshot and toggles a flag', (
    tester,
  ) async {
    await _openTab(tester, 'Dashboard');

    expect(find.textContaining('gate allowed'), findsOneWidget);
    expect(find.textContaining('WAL 0'), findsOneWidget);
    expect(find.text('checkout_v2'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('A12 the camera permission gate answers a typed result', (
    tester,
  ) async {
    await _openTab(tester, 'Account');

    await tester.tap(find.byIcon(Icons.camera_alt));
    await tester.pumpAndSettle();

    expect(find.text('granted'), findsOneWidget);
  });

  testWidgets(
    'A12 a denied camera permission is a typed failure naming the capability',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CommerceTabShell(permissionDialogs: _DeniedDialogs()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.camera_alt));
      await tester.pumpAndSettle();

      expect(find.text('permission denied: camera'), findsOneWidget);
    },
  );

  testWidgets('A4 the inspector lists tool calls on the dashboard', (
    tester,
  ) async {
    await _openTab(tester, 'Dashboard');
    await tester.pumpAndSettle();

    expect(find.textContaining('cart.add'), findsOneWidget);
    expect(find.textContaining('added'), findsOneWidget);
  });
}
