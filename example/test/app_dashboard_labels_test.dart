import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

/// The example's app version, mirrored from the shell composition root so a
/// test-built gate can be pinned to it.
const String _appVersion = '8.0.0-dev.70';

/// Boots the shell under a market scope, optionally with injected gate/breaker
/// seams (null = the shell builds its own, exactly like the real app).
Future<void> pumpShell(
  WidgetTester tester, {
  AppVersionGateService? versionGate,
  CircuitBreakerMiddleware<Object?, Object?>? breaker,
}) async {
  await tester.pumpWidget(
    _ShellHarness(
      market: FakeCatalog.marketContexts().first,
      versionGate: versionGate,
      breaker: breaker,
    ),
  );
  await tester.pumpAndSettle();
}

class _ShellHarness extends StatefulWidget {
  const _ShellHarness({
    required this.market,
    this.versionGate,
    this.breaker,
  });

  final ZfaMarketContext market;
  final AppVersionGateService? versionGate;
  final CircuitBreakerMiddleware<Object?, Object?>? breaker;

  @override
  State<_ShellHarness> createState() => _ShellHarnessState();
}

class _ShellHarnessState extends State<_ShellHarness> {
  late ZfaMarketContext _market = widget.market;

  @override
  Widget build(BuildContext context) => ZfaMarketScope(
    market: _market,
    child: MaterialApp(
      home: CommerceTabShell(
        versionGate: widget.versionGate,
        breaker: widget.breaker,
        onMarketChanged: (market) => setState(() => _market = market),
      ),
    ),
  );
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Forces a fresh dashboard snapshot (and therefore a fresh label row) by
/// toggling a flag, which the shell handles through its refresh path.
Future<void> refreshDashboard(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(SwitchListTile, 'checkout_v2'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dashboard: export diagnostic bundle shows the trace and closes', (
    tester,
  ) async {
    await pumpShell(tester);
    await openTab(tester, 'Dashboard');

    await tester.tap(find.text('Export diagnostic bundle (ZfaFlightRecorder)'));
    await tester.pumpAndSettle();
    expect(find.text('ZfaFlightRecorder diagnostic bundle'), findsOneWidget);

    // The dialog carries the frozen recorder ring as canonical .zfa.trace.json,
    // bound to this boot's app version and boot id.
    final trace = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data;
    expect(trace, contains('"bootId"'));
    expect(trace, contains(_appVersion));

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('ZfaFlightRecorder diagnostic bundle'), findsNothing);
  });

  testWidgets('dashboard: gate label reflects every AppVersionStatus arm', (
    tester,
  ) async {
    final market = FakeCatalog.marketContexts().first;
    final gate = AppVersionGateService(
      market: market,
      currentVersion: _appVersion,
    );
    await pumpShell(tester, versionGate: gate);
    await openTab(tester, 'Dashboard');
    expect(find.textContaining('gate allowed'), findsOneWidget);

    // forceUpgradeRequired -> blocked
    gate.applyPolicy(
      const ZfaAppVersionPolicy(minimumSupportedVersion: '99.0.0'),
    );
    await refreshDashboard(tester);
    expect(find.textContaining('gate blocked'), findsOneWidget);

    // regionalMaintenance -> blocked (separate arm, same label)
    gate.applyPolicy(
      ZfaAppVersionPolicy(
        maintenance: true,
        maintenanceCountries: <String>[market.countryCode],
      ),
    );
    await refreshDashboard(tester);
    expect(find.textContaining('gate blocked'), findsOneWidget);

    // softUpgradeAvailable -> updateRequired
    gate.applyPolicy(
      const ZfaAppVersionPolicy(latestVersion: '99.0.0'),
    );
    await refreshDashboard(tester);
    expect(find.textContaining('gate updateRequired'), findsOneWidget);
  });

  testWidgets('dashboard: breaker label reflects open and halfOpen', (
    tester,
  ) async {
    final clock = ZfaVirtualClock.atEpoch(DateTime.utc(2026, 1, 1));
    final breaker = CircuitBreakerMiddleware<Object?, Object?>(
      clock: clock,
      failureThreshold: 3,
      resetTimeout: const Duration(seconds: 30),
      channel: 'test',
    );
    await pumpShell(tester, breaker: breaker);
    await openTab(tester, 'Dashboard');
    expect(find.textContaining('breaker closed'), findsOneWidget);

    // Three consecutive retryable failures open it.
    for (var i = 0; i < 3; i++) {
      await breaker.intercept(
        1,
        ZfaContext.root(),
        (intent, ctx) async => Err<Object?, AppFailure>(
          AppFailure.timeout(message: 'boom'),
        ),
      );
    }
    await refreshDashboard(tester);
    expect(find.textContaining('breaker open'), findsOneWidget);

    // Past the reset window the next call is admitted as a half-open probe;
    // while that probe is in flight the breaker reads halfOpen.
    clock.advance(const Duration(seconds: 31));
    final probe = Completer<Result<Object?, AppFailure>>();
    final pending = breaker.intercept(
      2,
      ZfaContext.root(),
      (intent, ctx) => probe.future,
    );
    await refreshDashboard(tester);
    expect(find.textContaining('breaker halfOpen'), findsOneWidget);

    // Resolve the probe (success closes it again) so nothing dangles.
    probe.complete(Ok<Object?, AppFailure>(null));
    await pending;
  });
}