import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/xray/xray_test_client.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

import '../../bin/commerce_tui.dart' show composeCommerceTui, runCli;

void main() {
  test(
    'real composition: orders/flags/queues live against ZuraffaCommerceBundle',
    () async {
      final session = await composeCommerceTui(
        persistence: const ZfaPersistenceDescriptor.inMemory(),
        seed: false,
      );
      addTearDown(session.dispose);

      // orders are read from the shared container store, not a demo stand-in
      await session.orders.upsert(
        Order.fromTrusted(
          orderId: 'o-1',
          checkoutId: 'c-1',
          total: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
          status: 'placed',
          placedAt: DateTime.utc(2026, 12, 18),
        ),
      );
      var out = StringBuffer();
      expect(await runCli(['orders'], session.commands, out), 0);
      expect(out.toString(), contains('o-1 1000 USD'));

      // queues report the LIVE ZfaWalJournal depth, not a hardcoded zero:
      // appending one entry must show wal=1.
      await session.bootstrap.walJournal.appendWire(
        intentName: 'upload',
        wirePayload: <String, Object?>{'k': 'v'},
        replaySafe: true,
      );
      out = StringBuffer();
      expect(await runCli(['queues'], session.commands, out), 0);
      expect(out.toString(), contains('wal=1'));
      // outbox matches the real outbox storage depth (not hardcoded)
      final realOutbox =
          (await session.bootstrap.outboxStorage.readPending()).length;
      expect(out.toString(), contains('outbox=$realOutbox'));

      // flags toggle through the shared flag source
      out = StringBuffer();
      expect(
        await runCli(['flags', 'toggle', 'checkout_v2'], session.commands, out),
        0,
      );
      expect(out.toString(), contains('checkout_v2=true'));

      // X-Ray seam is bound to the real container store and queryable
      zfaXrayInstall(
        container: session.bootstrap.container,
        navigation: const _FakeNavigation(),
      );
      addTearDown(zfaXrayUninstall);
      final client = XrayTestClient(
        XrayInProcessTransport(<String, FutureOr<String> Function(String)>{
          XrayProbeSet.describe: (request) => zfaXrayDescribeJson(),
          XrayProbeSet.queryStore: zfaXrayQueryStoreJson,
          XrayProbeSet.dispatchIntent: zfaXrayDispatchIntentJson,
          XrayProbeSet.navigate: zfaXrayNavigateJson,
          XrayProbeSet.tree: zfaXrayTreeJson,
          XrayProbeSet.diff: zfaXrayDiffJson,
          XrayProbeSet.uiAct: zfaXrayUiActJson,
          XrayProbeSet.uiQuery: zfaXrayUiQueryJson,
          XrayProbeSet.seedStore: zfaXraySeedStoreJson,
          XrayProbeSet.waitTaskIdle: zfaXrayWaitTaskIdleJson,
        }),
      );
      final queried = await client.queryStore(store: 'Order');
      expect(queried['records'], isNotNull);
      expect(
        (queried['records'] as List).any(
          (r) => ((r as Map)['value'] as Map)['orderId'] == 'o-1',
        ),
        isTrue,
        reason: 'the seam reads the real container store with the seeded order',
      );
    },
  );
}

/// A static navigation port for the seam install in the composition test.
final class _FakeNavigation implements ZfaNavigationPort {
  const _FakeNavigation();

  @override
  ZfaRouteState get currentState => const ZfaRouteState(
        location: '/home',
        path: '/home',
        matchedLocation: '/home',
      );

  @override
  Stream<ZfaRouteState> get stateStream => const Stream<ZfaRouteState>.empty();

  @override
  List<ZfaRouteState> get windowStates => <ZfaRouteState>[currentState];

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      Future<Result<void, AppFailure>>.value(
        const Result<void, AppFailure>.ok(null),
      );

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      goNamed(
        name,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        context: context,
      );

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      goNamed(
        name,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        context: context,
      );

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) =>
      goNamed(
        name,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
        context: context,
      );

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) =>
      goNamed(uri.path, context: context);

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) =>
      Future<Result<void, AppFailure>>.value(
        const Result<void, AppFailure>.ok(null),
      );

  @override
  Future<void> dispose() async {}
}
