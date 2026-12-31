// Live X-Ray E2E for #105: the generated ext.zuraffa.* seam driven through
// XrayTestClient (in-process transport) against the real commerce kernel,
// the zuraffa_agent inspector hook, live streams, and a release-mode guard
// proving the bridge tree-shakes out of an AOT binary.
//
// Each test boots the commerce composition's pure-Dart kernel (the same
// ZuraffaBootstrap the VM CLI composition uses), installs the generated seam
// over the real container, and drives every probe by name; the seam is
// uninstalled in tearDown so no state leaks between tests. The UiHook is the
// seam's designed injection point; the app wiring (commerce_tab_shell_state)
// registers the zuraffa_ui-backed adapter in its place.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_agent/zuraffa_agent.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/xray/xray_test_client.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

/// A navigation port that records the last routed location.
final class _FakeNavigation implements ZfaNavigationPort {
  ZfaRouteState _state = const ZfaRouteState(
    location: '/',
    path: '/',
    matchedLocation: '/',
  );

  @override
  ZfaRouteState get currentState => _state;

  @override
  Stream<ZfaRouteState> get stateStream => const Stream<ZfaRouteState>.empty();

  @override
  List<ZfaRouteState> get windowStates => <ZfaRouteState>[_state];

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) {
    _state = ZfaRouteState(
      location: '/$name',
      path: name,
      matchedLocation: name,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
    );
    return Future<Result<void, AppFailure>>.value(
      const Result<void, AppFailure>.ok(null),
    );
  }

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => goNamed(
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
  }) => goNamed(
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
  }) => goNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    context: context,
  );

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) => goNamed(uri.path, context: context);

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) =>
      Future<Result<void, AppFailure>>.value(
        const Result<void, AppFailure>.ok(null),
      );

  @override
  Future<void> dispose() async {}
}

/// A test-side UiNode hook: the seam's designed injection point. The app
/// wiring registers the zuraffa_ui-backed adapter in its place.
final class _TestUiHook implements ZfaXrayUiHook {
  @override
  Map<String, Object?> treeJson() => <String, Object?>{
    'root': <String, Object?>{
      'contractId': 'home.screen',
      'type': 'screen',
      'children': <Object?>[
        <String, Object?>{'contractId': 'home.products', 'type': 'collection'},
      ],
    },
  };

  @override
  Map<String, Object?> diffJson(
    Map<String, Object?> before,
    Map<String, Object?> after,
  ) => <String, Object?>{
    'before': before,
    'after': after,
    'added': const <String>[],
    'removed': const <String>[],
    'changed': const <String>[],
  };

  @override
  Map<String, Object?> query(Map<String, Object?> request) => <String, Object?>{
    'contractId': request['contractId'],
    'text': 'live',
    'hitTestable': true,
  };

  @override
  Future<Map<String, Object?>> act(Map<String, Object?> request) async =>
      <String, Object?>{
        'acted': true,
        'action': request['action'],
        'target': request['target'],
      };
}

void main() {
  group('xray seam (live, #105) — commerce kernel, generated seam, agent', () {
    late ZuraffaBootstrap app;
    late _FakeNavigation nav;
    late XrayTestClient client;

    /// A binding that fires an async dispatch through the seam's Future path.
    var asyncFired = false;

    Future<void> installLiveSeam() async {
      final booted = await ZuraffaBootstrap.run(
        descriptors: <ZorphyEntityDescriptor>[Order.descriptor],
        modules: const <ZfaModule>[],
        persistence: const ZfaPersistenceDescriptor.inMemory(),
      );
      app = booted.valueOrNull!;
      addTearDown(app.dispose);
      nav = _FakeNavigation();

      zfaXrayInstall(
        container: app.container,
        navigation: nav,
        intents: <String, ZfaXrayIntentBinding>{
          'AddToCart': ZfaXrayIntentBinding(
            decode: (wire) => AddToCartIntent.fromWire(
              wire,
              mode: ZorphyWireMode.strict,
            ).getOrThrow(),
            dispatch: (intent) => <String, Object?>{
              'intent': 'AddToCart',
              'accepted': true,
              'intentType': intent.runtimeType.toString(),
            },
          ),
          'AsyncProbe': ZfaXrayIntentBinding(
            decode: (wire) => AddToCartIntent.fromWire(
              wire,
              mode: ZorphyWireMode.strict,
            ).getOrThrow(),
            dispatch: (intent) async {
              await Future<void>.delayed(const Duration(milliseconds: 5));
              asyncFired = true;
              return <String, Object?>{'fired': true};
            },
          ),
        },
        streams: <String, ZfaXrayStreamBinding>{
          'ticks': ZfaXrayStreamBinding(
            open: (payload) => Stream<Map<String, Object?>>.fromIterable(
              <Map<String, Object?>>[
                <String, Object?>{'n': 1},
                <String, Object?>{'n': 2},
              ],
            ),
          ),
        },
      );
      zfaXrayRegisterUiHook(_TestUiHook());
      client = XrayTestClient(
        XrayInProcessTransport(<String, FutureOr<String> Function(String)>{
          XrayProbeSet.describe: (request) => zfaXrayDescribeJson(),
          XrayProbeSet.queryStore: zfaXrayQueryStoreJson,
          XrayProbeSet.dispatchIntent: zfaXrayDispatchIntentJson,
          XrayProbeSet.navigate: zfaXrayNavigateJson,
          XrayProbeSet.openStream: zfaXrayOpenStreamJson,
          XrayProbeSet.pollStream: zfaXrayPollStreamJson,
          XrayProbeSet.cancelStream: zfaXrayCancelStreamJson,
          XrayProbeSet.tree: zfaXrayTreeJson,
          XrayProbeSet.diff: zfaXrayDiffJson,
          XrayProbeSet.uiAct: zfaXrayUiActJson,
          XrayProbeSet.uiQuery: zfaXrayUiQueryJson,
          XrayProbeSet.seedStore: zfaXraySeedStoreJson,
          XrayProbeSet.waitTaskIdle: zfaXrayWaitTaskIdleJson,
        }),
      );
    }

    setUp(installLiveSeam);
    tearDown(zfaXrayUninstall);

    test('describe answers the installed seam', () async {
      final described = await client.describe();
      expect(described, isNotEmpty);
      expect(described['route'], '/');
      expect(described['intents'], contains('AddToCart'));
      expect(described['ui'], isTrue);
    });

    test('queryStore seeds and answers a seeded Order positively', () async {
      final seeded = await client.seedStore(
        store: 'Order',
        records: <Map<String, Object?>>[
          Order.fromTrusted(
            orderId: 'o-live-1',
            checkoutId: 'co-live-1',
            status: 'placed',
            placedAt: DateTime.utc(2026, 12, 31),
            total: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
          ).toWire(),
        ],
      );
      expect(seeded['store'], 'Order');
      expect(seeded['seeded'], 1, reason: '$seeded');

      final queried = await client.queryStore(store: 'Order');
      expect(queried['total'], 1, reason: '$queried');
      final records = (queried['records'] as List)
          .map((e) => e as Map<String, Object?>)
          .toList();
      expect(
        records.any((r) => (r['value'] as Map)['orderId'] == 'o-live-1'),
        isTrue,
        reason: 'seeded order must come back from the live store',
      );
    });

    test('dispatchIntent runs a real decoded intent positively', () async {
      final wire = AddToCartIntentWireFixtures.validMap();
      final result = await client.dispatchIntent(
        intent: 'AddToCart',
        arguments: wire,
      );
      expect(result['accepted'], isTrue, reason: '$result');
      expect(result['data'], isA<Map<String, Object?>>());
      expect(
        (result['data'] as Map)['intentType'],
        contains('AddToCartIntent'),
      );
    });

    test('dispatchIntent fires an async binding through the seam', () async {
      asyncFired = false;
      final wire = AddToCartIntentWireFixtures.validMap();
      final result = await client.dispatchIntent(
        intent: 'AsyncProbe',
        arguments: wire,
      );
      expect(result['accepted'], isTrue, reason: '$result');
      expect(
        result['pending'],
        isTrue,
        reason: 'async use cases answer pending',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(asyncFired, isTrue, reason: 'async binding must fire');
    });

    test(
      'dispatchIntent answers an unknown intent as a structured miss',
      () async {
        await expectLater(
          client.dispatchIntent(
            intent: 'NoSuchIntent',
            arguments: const <String, Object?>{},
          ),
          throwsA(isA<AppFailure>()),
        );
      },
    );

    test(
      'dispatchIntent surfaces a fromWire rejection as the app verdict',
      () async {
        final corrupt = AddToCartIntentWireFixtures.corruptMaps().first;
        final result = await client.dispatchIntent(
          intent: 'AddToCart',
          arguments: corrupt,
        );
        expect(result['accepted'], isFalse);
        expect(result['rejection'], isNotNull);
      },
    );

    test('navigate moves the route and answers the port verdict', () async {
      final navResult = await client.navigate(name: 'cart');
      expect(navResult['ok'], isTrue, reason: '$navResult');
      expect(nav.currentState.location, '/cart');
    });

    test('stream open, poll, and cancel round-trip live', () async {
      final opened = await client.openStream(stream: 'ticks');
      final streamId = opened['streamId'] as String;
      await Future<void>.delayed(Duration.zero);
      final polled = await client.pollStream(streamId: streamId);
      expect(polled['events'], hasLength(2));
      final cancelled = await client.cancelStream(streamId: streamId);
      expect(cancelled['cancelled'], isTrue);
    });

    test('tree and diff answer the attached UiNode hook', () async {
      final tree = await client.tree();
      expect((tree['tree'] as Map<String, Object?>)['root'], isNotNull);
      final diff = await client.diff();
      expect(diff['diff'], isNotNull);
    });

    test('ui act and query answer the attached hook', () async {
      final act = await client.uiAct(action: 'tap', target: 'home.products');
      expect(act['action'], 'tap');
      expect(act['target'], 'home.products');
      expect((act['result'] as Map<String, Object?>)['acted'], isTrue);
      final query = await client.uiQuery(contractId: 'home.products');
      expect(
        (query['result'] as Map<String, Object?>)['contractId'],
        'home.products',
      );
    });

    test('agent.* inspector hook registers and answers', () async {
      AgentXray.attach(sessionId: 'live-test');
      expect(
        registerAgentXrayExtensions(),
        isTrue,
        reason: 'the agent inspector registers in debug/profile builds',
      );
      expect(AgentXray.active, isNotNull, reason: 'an inspector is attached');

      final describe = handleAgentXrayExtension('ext.zuraffa.agent.describe', {
        'request': jsonEncode(const <String, Object?>{}),
      });
      expect(describe, isNotNull, reason: 'agent.describe must answer');
      expect(jsonDecode(describe!), isA<Map<String, Object?>>());

      final query = handleAgentXrayExtension('ext.zuraffa.agent.query', {
        'request': jsonEncode(const <String, Object?>{'kind': 'all'}),
      });
      expect(query, isNotNull, reason: 'agent.query must answer');
    });
  });

  group('xray seam (live, #105) — release AOT guard', () {
    test('a release AOT binary carries no extension registration', () async {
      final executable = Platform.resolvedExecutable;
      if (!executable.split(Platform.pathSeparator).last.startsWith('dart')) {
        markTestSkipped('AOT probe needs the Dart VM executable');
        return;
      }
      final directory = Directory.systemTemp.createTempSync('zfa_live_');
      addTearDown(() => directory.deleteSync(recursive: true));
      final entrypoint = File('${directory.path}/release_probe.dart')
        ..writeAsStringSync(
          "import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';\n"
          'void main() {\n'
          "  print('live-release-probe');\n"
          '  zfaXrayInstall(\n'
          "    container: throw StateError('release probe'),\n"
          "    navigation: throw StateError('release probe'),\n"
          '  );\n'
          '}\n',
        );
      final binary = '${directory.path}/release_probe';
      final compiled = await Process.run(executable, <String>[
        'compile',
        'exe',
        '--packages=${Directory.current.path}/.dart_tool/package_config.json',
        '--output=$binary',
        entrypoint.path,
      ]);
      expect(
        compiled.exitCode,
        0,
        reason: '${compiled.stdout}\n${compiled.stderr}',
      );
      final bytes = File(binary).readAsBytesSync();
      bool carries(String needle) {
        final pattern = utf8.encode(needle);
        for (var start = 0; start + pattern.length <= bytes.length; start++) {
          var matches = true;
          for (var index = 0; index < pattern.length; index++) {
            if (bytes[start + index] != pattern[index]) {
              matches = false;
              break;
            }
          }
          if (matches) return true;
        }
        return false;
      }

      expect(carries('live-release-probe'), isTrue);
      expect(
        carries('ext.zuraffa.'),
        isFalse,
        reason: 'release must tree-shake every extension registration',
      );
    });
  });
}
