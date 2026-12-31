// Live X-Ray E2E for #105: the generated ext.zuraffa.* seam driven through
// XrayTestClient (in-process transport), the zuraffa_agent inspector hook, and
// a release-mode guard proving the bridge tree-shakes out of an AOT binary.
//
// The harness boots the commerce composition's pure-Dart kernel (the same
// ZuraffaBootstrap the VM CLI composition uses), installs the generated seam
// over the real container, and drives every probe by name. The UiHook is the
// seam's designed injection point; the app wiring (commerce_tab_shell_state)
// registers the zuraffa_ui-backed adapter in place of this test hook.
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa/zuraffa.dart';
import 'package:zuraffa_agent/zuraffa_agent.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/add_to_cart_intent/'
    'add_to_cart_intent.dart';
import 'package:zuraffa_commerce_example/src/xray/xray_test_client.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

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

/// A test-side UiNode hook: the seam's designed injection point. The app
/// wiring registers the zuraffa_ui-backed adapter in its place.
final class _TestUiHook implements ZfaXrayUiHook {
  @override
  Map<String, Object?> treeJson() => <String, Object?>{
        'root': <String, Object?>{
          'contractId': 'home.screen',
          'type': 'screen',
          'children': <Object?>[
            <String, Object?>{
              'contractId': 'home.products',
              'type': 'collection',
            },
          ],
        },
      };

  @override
  Map<String, Object?> diffJson(
    Map<String, Object?> before,
    Map<String, Object?> after,
  ) =>
      <String, Object?>{
        'before': before,
        'after': after,
        'added': const <String>[],
        'removed': const <String>[],
        'changed': const <String>[],
      };

  @override
  Map<String, Object?> query(Map<String, Object?> request) =>
      <String, Object?>{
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
  group('xray seam (live, #105)', () {
    late ZuraffaBootstrap app;
    late _FakeNavigation nav;
    late XrayTestClient client;

    /// A binding that fires an async dispatch through the seam's Future path.
    var asyncFired = false;

    setUpAll(() async {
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
      );
      zfaXrayRegisterUiHook(_TestUiHook());
      client = XrayTestClient(
        XrayInProcessTransport(<String, FutureOr<String> Function(String)>{
          XrayProbeSet.describe: zfaXrayDescribeJson,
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
    });

    tearDown(zfaXrayUninstall);

    test('describe answers the installed seam', () async {
      final described = await client.describe();
      expect(described, isNotEmpty);
    });

    test('queryStore answers a seeded Order positively', () async {
      final seeded = await client.seedStore(
        store: 'Order',
        records: <Map<String, Object?>>[
          Order.fromTrusted(
            orderId: 'o-live-1',
            total: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
          ).toWire(),
        ],
      );
      expect(seeded['accepted'], isTrue, reason: '$seeded');

      final queried = await client.queryStore(store: 'Order');
      expect(queried['records'], isNotNull);
      final records = (queried['records'] as List)
          .map((e) => e as Map<String, Object?>)
          .toList();
      expect(
        records.any((r) => r['orderId'] == 'o-live-1'),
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
      expect(result['intentType'], contains('AddToCartIntent'));
    });

    test('dispatchIntent fires an async binding through the seam', () async {
      asyncFired = false;
      final wire = AddToCartIntentWireFixtures.validMap();
      await client.dispatchIntent(intent: 'AsyncProbe', arguments: wire);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(asyncFired, isTrue, reason: 'async binding must fire');
    });

    test('dispatchIntent answers an unknown intent as a structured miss',
        () async {
      final result = await client.dispatchIntent(
        intent: 'NoSuchIntent',
        arguments: const <String, Object?>{},
      );
      expect(result['accepted'], isFalse);
      expect(result['rejection'], isNotNull);
    });

    test('dispatchIntent surfaces a fromWire rejection as the app verdict',
        () async {
      final corrupt = AddToCartIntentWireFixtures.corruptMaps().first;
      final result = await client.dispatchIntent(
        intent: 'AddToCart',
        arguments: corrupt,
      );
      expect(result['accepted'], isFalse);
      expect(result['rejection'], isNotNull);
    });

    test('navigate moves the route and answers the port verdict', () async {
      final navResult = await client.navigate(name: 'cart');
      expect(navResult['accepted'], isTrue, reason: '$navResult');
      expect(nav.currentState.location, '/cart');
    });

    test('tree and diff answer the attached UiNode hook', () async {
      final tree = await client.tree();
      expect((tree['tree'] as Map<String, Object?>)['root'], isNotNull);
      final diff = await client.diff();
      expect(diff['diff'], isNotNull);
    });

    test('ui act and query answer the attached hook', () async {
      final act = await client.uiAct(action: 'tap', target: 'home.products');
      expect(act['acted'], isTrue);
      final query = await client.uiQuery(contractId: 'home.products');
      expect(query['result']['contractId'], 'home.products');
    });

    test('agent.* inspector extensions are registered and answer',
        () async {
      final describe =
          await developer.invokeExtension('ext.zuraffa.agent.describe', {
        'request': jsonEncode(const <String, Object?>{}),
      });
      expect(describe, isNot(contains('extensionError')));
      final decoded = jsonDecode(describe.result as String);
      expect(decoded, isA<Map<String, Object?>>());

      final query =
          await developer.invokeExtension('ext.zuraffa.agent.query', {
        'request': jsonEncode(const <String, Object?>{'kind': 'all'}),
      });
      expect(query, isNot(contains('extensionError')));
    });

    test('a release AOT binary carries no extension registration',
        () async {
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
      expect(compiled.exitCode, 0, reason: '${compiled.stdout}\n${compiled.stderr}');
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
