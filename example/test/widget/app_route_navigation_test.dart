import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import '../support/pump_app.dart';

/// The shell's router delegate, published as a `ZfaNavigationPort` in the
/// shell's scope (the delegate is the port itself).
ZfaRouterDelegate _delegate(WidgetTester tester) {
  final el = tester.element(find.byType(NavigationBar).first);
  final port = el
      .dependOnInheritedWidgetOfExactType<ZfaScope<ZfaNavigationPort>>()
      ?.value;
  return port as ZfaRouterDelegate;
}

Future<void> _push(
  WidgetTester tester,
  String name, {
  Map<String, String> pathParameters = const <String, String>{},
}) async {
  await _delegate(tester).pushNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: const <String, String>{},
    context: ZfaContext.root(),
  );
  await tester.pumpAndSettle();
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.tap(find.text('Account').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
  expect(find.text('Signed in as cust-1'), findsOneWidget);
}

void main() {
  testWidgets(
    'routes: /checkout renders its scaffold for an authenticated shopper',
    (tester) async {
      await pumpExampleApp(tester);
      await _signIn(tester);

      await _push(tester, 'checkout');

      // The bare /checkout route scaffold, not the cart's 3-D Secure flow.
      expect(find.text('Begin checkout'), findsOneWidget);
      expect(find.text('3-D Secure'), findsNothing);
    },
  );

  testWidgets('routes: an unknown product slug shows the not-found body', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    await _push(
      tester,
      'productDetail',
      pathParameters: const <String, String>{'slug': 'NO-SUCH-SKU'},
    );

    expect(find.text('No product for NO-SUCH-SKU'), findsOneWidget);
  });

  testWidgets(
    'routes: the not-yet-built admin/assistant/scanner placeholders render',
    (tester) async {
      await pumpExampleApp(tester);
      await _signIn(tester);
      // Switch the active tenant to the admin tenant so the AdminGuards pass.
      await tester.tap(find.text('Store Admin'));
      await tester.pumpAndSettle();

      // Every route in the shared placeholder case renders it; walking each one
      // also exercises each case label in `app.dart`'s `_buildRoute`.
      for (final entry in <String, String>{
        'adminStudio': '/admin/studio',
        'adminImporter': '/admin/importer',
        'adminPromos': '/admin/promos',
        'assistant': '/assistant',
        'scanner': '/scanner',
      }.entries) {
        await _push(tester, entry.key);
        expect(
          find.textContaining('${entry.value} is not built yet'),
          findsOneWidget,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    },
  );
}
