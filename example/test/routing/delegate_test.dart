import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';

void main() {
  testWidgets('A18/U31 each tab keeps its nested back stack', (tester) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'shell',
          path: '/',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'home',
              path: '/home',
              builder: (_) => const Text('Home view'),
            ),
            ZfaTabDestination(
              name: 'search',
              path: '/search',
              builder: (_) => const Text('Search view'),
            ),
          ],
          tabShellBuilder: (navigator) => navigator,
        ),
      ],
    );
    final router = ZfaAppRouter(
      routerDelegate: delegate,
      routeInformationParser: const ZfaRouteInformationParser(),
      navigationPort: delegate,
    );

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router.routerConfig),
    );
    // The router reports its state back into the information provider, so the
    // tree never goes fully quiet: pump fixed frames instead of settling.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final home = delegate.tabNavigatorKey('home').currentState!;
    home.push(
      MaterialPageRoute<void>(builder: (_) => const Text('Pushed on home')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(home.canPop(), isTrue);

    // Switch to the search tab: its stack is its own.
    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(delegate.currentTab, 1);
    expect(find.text('Search view'), findsOneWidget);
    expect(
      delegate.tabNavigatorKey('search').currentState!.canPop(),
      isFalse,
      reason: 'the search tab never received the home tab push',
    );

    // Back to home: the pushed page is still on its stack.
    tester
        .widget<ZfaTabShellNavigator>(find.byType(ZfaTabShellNavigator))
        .select(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Pushed on home'), findsOneWidget);
  });
}
