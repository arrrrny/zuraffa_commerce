import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart'
    show Builder, Column, MainAxisSize, SizedBox, Text, Widget;
import 'package:flutter_test/flutter_test.dart';
import 'package:vendure/vendure.dart' as vendure;
import 'package:zuraffa_commerce/ai.dart' as ai;
import 'package:zuraffa_commerce/commerce.dart' as commerce;
import 'package:zuraffa_commerce/native.dart' as native_pkg;
import 'package:zuraffa_commerce/plugins.dart' as plugins;
import 'package:zuraffa_commerce/testing.dart' as testing;
import 'package:zuraffa_commerce/ui.dart' as ui;
import 'package:zuraffa_commerce/zuraffa_commerce.dart' as umbrella;
import 'package:zuraffa_commerce_example/src/application/identity/cart_merge_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/market/market_table.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';
import 'package:zuraffa_commerce_example/src/presentation/money_format.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';
import 'package:zuraffa_core/testing.dart' as core_testing;
import 'package:zuraffa_minio/zuraffa_minio.dart' as minio;
import 'package:zuraffa_webview/zuraffa_webview.dart' as webview;

import '../bin/commerce_tui.dart' show runCli;

import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';

void _pass(String reqId, String title) {
  stdout.writeln('[PASS] $reqId: $title');
}

/// Admin-preview channel query decoded with the generated `Channel`.
commerce.GraphqlOperation<Map<String, Object?>, commerce.Channel>
_adminChannelQuery() =>
    commerce.GraphqlOperation<Map<String, Object?>, commerce.Channel>(
      document:
          'query Channels { channels { items { id code token } totalItems } }',
      operationName: 'Channels',
      decodeData: (data) {
        final channels = data['channels']! as Map<String, Object?>;
        final items = channels['items']! as List<Object?>;
        return commerce.Channel.fromWire(items.first as Map<String, Object?>);
      },
    );

void main() {
  final passed = <String>[];

  tearDownAll(() {
    if (passed.length == 10) {
      stdout.writeln('ALL CHECKS PASSED (${passed.length}/10 requirements)');
    }
  });

  test('REQ-01: Umbrella Composition & Conflict Pinning', () {
    final barrel = File('../lib/zuraffa_commerce.dart');
    expect(barrel.existsSync(), isTrue);

    final exports = RegExp(r"export '([^']+)'(?:\s+(?:hide|show)\s[^;]+)?;")
        .allMatches(barrel.readAsStringSync())
        .map((match) => match.group(1))
        .toList();
    expect(exports, <String>[
      'commerce.dart',
      'ui.dart',
      'plugins.dart',
      'ai.dart',
      'native.dart',
      'testing.dart',
    ]);

    // All 10 unique local primary symbols reachable through one umbrella import.
    final types = <Type>[
      umbrella.ZuraffaCommerceBundle,
      umbrella.ZuraffaCommerceConfig,
      umbrella.CommerceScenarioState,
      umbrella.CompetitorPrice,
      umbrella.SupplierStock,
      umbrella.CommerceBrowserAgentPort,
      umbrella.MockVendureCommerce,
      umbrella.MockCommerceBrowserAgentPort,
      umbrella.FakeGraphQLPort,
    ];
    expect(types, hasLength(9));
    expect(umbrella.zfaDefaultMarket.currencyCode, 'USD');

    // Conflict winners match root test/export_conflicts_test.dart.
    expect(umbrella.Tag, vendure.Tag);
    expect(umbrella.$Tag, vendure.$Tag);
    expect(umbrella.TagCopyWith, vendure.TagCopyWith);
    expect(umbrella.TagFields, vendure.TagFields);
    expect(umbrella.TagLenses, vendure.TagLenses);
    expect(umbrella.TagMockData, vendure.TagMockData);
    expect(umbrella.Redirect, webview.Redirect);
    expect(umbrella.Redirect, isNot(minio.Redirect));
    expect(native_pkg.IsolateComputePool, isNotNull);

    passed.add('REQ-01');
    _pass('REQ-01', 'Umbrella Composition & Conflict Pinning');
  });

  test('REQ-02: Bundle, Config & Default Market', () async {
    // Explicit verification of zfaDefaultMarket.
    expect(commerce.zfaDefaultMarket.languageTag, 'en-US');
    expect(commerce.zfaDefaultMarket.countryCode, 'US');
    expect(commerce.zfaDefaultMarket.currencyCode, 'USD');
    expect(commerce.zfaDefaultMarket.timeZoneId, 'America/New_York');
    expect(commerce.zfaDefaultMarket.isRtl, isFalse);

    // Mock-first default.
    final mockConfig = commerce.ZuraffaCommerceConfig();
    expect(mockConfig.initialMarket, commerce.zfaDefaultMarket);
    expect(mockConfig.vendureEndpoint, isNull);
    expect(mockConfig.isMockFirst, isTrue);
    expect(
      mockConfig.validate(),
      isA<commerce.Ok<void, commerce.AppFailure>>(),
    );

    // Live swap & generated copyWith null-clearing.
    final liveUri = Uri.parse('https://shop.example/shop-api');
    final liveConfig = mockConfig.copyWith(vendureEndpoint: liveUri);
    expect(liveConfig.isMockFirst, isFalse);
    expect(liveConfig.vendureEndpoint, liveUri);
    expect(
      liveConfig.validate(),
      isA<commerce.Ok<void, commerce.AppFailure>>(),
    );

    final cleared = liveConfig.copyWith(vendureEndpoint: null);
    expect(cleared.isMockFirst, isTrue);
    expect(cleared.vendureEndpoint, isNull);

    // Invalid endpoints return typed boundaryViolation, never throw.
    for (final raw in <String>[
      'ftp://shop.example',
      'shop-api',
      'https:///shop-api',
    ]) {
      final failure = commerce.ZuraffaCommerceConfig(
        vendureEndpoint: Uri.parse(raw),
      ).validate().errorOrNull;
      expect(failure, isA<commerce.BoundaryViolationFailure>(), reason: raw);
      final violation =
          (failure as commerce.BoundaryViolationFailure).violations.single;
      expect(violation.path, 'vendureEndpoint', reason: raw);
    }

    // Wire round-trip (toWire / fromWire) + malformed URI rejection.
    final wire = liveConfig.toWire();
    final decoded = commerce.ZuraffaCommerceConfig.fromWire(
      wire,
      mode: commerce.ZorphyWireMode.strict,
    );
    expect(decoded.isOk, isTrue);
    expect(decoded.valueOrNull, liveConfig);

    final badWire = commerce.ZuraffaCommerceConfig.fromWire(<String, Object?>{
      'vendureEndpoint': '://not-a-uri',
    }, mode: commerce.ZorphyWireMode.strict);
    expect(
      badWire,
      isA<commerce.BoundaryErr<commerce.ZuraffaCommerceConfig>>(),
    );
    final badWireErr =
        badWire as commerce.BoundaryErr<commerce.ZuraffaCommerceConfig>;
    expect(
      badWireErr.violations.any((v) => v.path == '/vendureEndpoint'),
      isTrue,
    );

    // Mock-first bundle composition & owned temp dir cleanup on stop().
    final bundle = commerce.ZuraffaCommerceBundle(config: mockConfig);
    final sessionDir = bundle.modules
        .whereType<plugins.SessionModule>()
        .single
        .storeDir;
    expect(bundle.id, 'zuraffa_commerce');
    expect(sessionDir.existsSync(), isTrue);
    await bundle.stop();
    expect(sessionDir.existsSync(), isFalse);

    passed.add('REQ-02');
    _pass('REQ-02', 'Bundle, Config & Default Market');
  });

  test('REQ-03: Core, GraphQL & Vendure Re-exports', () async {
    final surface = <Type>[
      commerce.ZfaModule,
      commerce.GraphqlPort,
      commerce.GraphqlOperation,
      commerce.VendureClient,
      commerce.VendureConfig,
      commerce.VendureChannelInterceptor,
      commerce.ZfaMarketContext,
      commerce.AppFailure,
    ];
    expect(surface, hasLength(8));

    // Confirm vendure-api-key header contract (NOT Authorization: Bearer).
    final interceptor = commerce.VendureChannelInterceptor(
      config: commerce.VendureConfig(
        endpoint: 'https://commerce.zuraffa.com/shop-api',
        apiKey: 'id:secret',
        channelToken: 'channel-1',
      ),
    );
    final headers = await interceptor.headersFor(commerce.ZfaContext.root());
    expect(headers['vendure-api-key'], 'id:secret');
    expect(headers['vendure-token'], 'channel-1');
    expect(headers.containsKey('Authorization'), isFalse);

    // Offline loopback HttpServer check exercising HttpGraphqlTransport.
    Map<String, String>? seenHeaders;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      seenHeaders = <String, String>{};
      request.headers.forEach((name, values) {
        seenHeaders![name.toLowerCase()] = values.join(',');
      });
      await utf8.decoder.bind(request).join();
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode(<String, Object?>{
            'data': <String, Object?>{
              'activeChannel': <String, Object?>{'code': 'default'},
            },
          }),
        );
      await request.response.close();
    });

    // TestWidgetsFlutterBinding installs a global 400-only HttpClient; clear it
    // for this loopback contract check, then restore it.
    final previousOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      final transport = commerce.HttpGraphqlTransport(
        endpoint: Uri.parse('http://127.0.0.1:${server.port}/shop-api'),
      );
      addTearDown(transport.close);
      final response = await transport.send(
        const commerce.GraphqlRequest(
          document: 'query ActiveChannel { activeChannel { code } }',
          operationName: 'ActiveChannel',
          headers: <String, String>{'vendure-api-key': 'loopback:key'},
        ),
        context: commerce.ZfaContext.root(),
      );
      expect(response.isOk, isTrue, reason: '${response.errorOrNull}');
      expect(response.valueOrNull!.statusCode, HttpStatus.ok);
      expect(seenHeaders?['vendure-api-key'], 'loopback:key');
      expect(seenHeaders?.containsKey('authorization'), isFalse);
    } finally {
      HttpOverrides.global = previousOverrides;
    }

    passed.add('REQ-03');
    _pass('REQ-03', 'Core, GraphQL & Vendure Re-exports');
  });

  testWidgets('REQ-04: UI Stack Umbrella Re-exports', (tester) async {
    final surface = <Type>[
      ui.ZuraffaAppRunner,
      ui.ZfaButton,
      ui.MarkdownBuilder,
      ui.DartPadAnalyzer,
    ];
    expect(surface, hasLength(4));

    final codeController = ui.CodeController(text: 'void main() {}');
    addTearDown(codeController.dispose);

    String? scopedValue;
    await tester.pumpWidget(
      ui.ZuraffaApp(
        home: ui.ZfaScope<String>(
          value: 'commerce-ui-ok',
          child: Builder(
            builder: (context) {
              scopedValue = ui.ZfaScope.of<String>(context);
              return ui.ZfaCard(
                title: const Text('Storefront Card'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const ui.MarkdownBody(data: '**Certified** UI'),
                    SizedBox(
                      height: 80,
                      child: ui.CodeField(controller: codeController),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    expect(scopedValue, 'commerce-ui-ok');
    expect(find.text('Storefront Card'), findsOneWidget);
    expect(find.byType(ui.MarkdownBody), findsOneWidget);
    expect(find.byType(ui.CodeField), findsOneWidget);

    passed.add('REQ-04');
    _pass('REQ-04', 'UI Stack Umbrella Re-exports');
  });

  test('REQ-05: Plugins Barrel & Conflict Resolution', () {
    final surface = <Type>[
      plugins.AuthModule,
      plugins.DashboardModule,
      plugins.FilePickerModule,
      plugins.IntentsModule,
      plugins.MessagingModule,
      plugins.Cookie,
      plugins.Minio,
      plugins.NotificationsModule,
      plugins.ObservabilityModule,
      plugins.PermissionsModule,
      plugins.PurchaseModule,
      plugins.SessionModule,
      plugins.StorageModule,
      plugins.SubscriptionsModule,
    ];
    expect(surface, hasLength(14));

    final resolved = <Type>[
      plugins.EntityQuery,
      plugins.Freshness,
      plugins.EntitlementPatch,
      plugins.PortableSession,
      plugins.AuthCredentials,
      plugins.Redirect,
      plugins.$Redirect,
      plugins.RedirectCopyWith,
      plugins.RedirectFields,
      plugins.RedirectLenses,
      plugins.RedirectMockData,
    ];
    expect(resolved, hasLength(11));
    expect(plugins.Redirect, webview.Redirect);
    expect(plugins.Redirect, isNot(minio.Redirect));

    passed.add('REQ-05');
    _pass('REQ-05', 'Plugins Barrel & Conflict Resolution');
  });

  test('REQ-06: AI Agent & Browser Port Abstraction', () async {
    expect(ai.ZuraffaAgentPackageModule, isNotNull);

    final fixedNow = DateTime.utc(2026, 12, 27, 12);
    // Construct SupplierStock explicitly (previously uncovered primary symbol).
    final ai.SupplierStock manualStock = (
      sku: 'SKU-MANUAL-1',
      available: 0,
      backordered: true,
      observedAt: fixedNow,
    );
    expect(manualStock.sku, 'SKU-MANUAL-1');
    expect(manualStock.available, 0);
    expect(manualStock.backordered, isTrue);
    expect(manualStock.observedAt, fixedNow);

    for (final state in ai.CommerceScenarioState.values) {
      final ai.CommerceBrowserAgentPort port =
          testing.MockCommerceBrowserAgentPort(
            state: state,
            now: () => fixedNow,
            timeoutDelay: Duration.zero,
            delay: (_) async {},
          );

      final priceResult = await port.checkCompetitorPrice(
        Uri.parse('https://competitor.example/item/1'),
      );
      final stockResult = await port.probeSupplierStock(sku: 'SKU-1');

      switch (state) {
        case ai.CommerceScenarioState.happyPath:
          final price = priceResult.valueOrNull!;
          expect(price.price.amountMinor, 12999);
          expect(price.observedAt, fixedNow);
          final stock = stockResult.valueOrNull!;
          expect(stock.sku, 'SKU-1');
          expect(stock.available, 12);
          expect(stock.backordered, isFalse);
          expect(stock.observedAt, fixedNow);
        case ai.CommerceScenarioState.empty:
          expect(priceResult.isOk, isTrue);
          expect(priceResult.valueOrNull, isNull);
          expect(stockResult.isOk, isTrue);
          expect(stockResult.valueOrNull, isNull);
        case ai.CommerceScenarioState.failure:
          expect(priceResult.errorOrNull, isA<commerce.NetworkFailure>());
          expect(stockResult.errorOrNull, isA<commerce.NetworkFailure>());
        case ai.CommerceScenarioState.timeout:
          expect(priceResult.errorOrNull, isA<commerce.TimeoutFailure>());
          expect(stockResult.errorOrNull, isA<commerce.TimeoutFailure>());
        case ai.CommerceScenarioState.cancelled:
          expect(priceResult.errorOrNull, isA<commerce.CancelledFailure>());
          expect(stockResult.errorOrNull, isA<commerce.CancelledFailure>());
      }
    }

    // Private browser packages must never appear in manifests.
    for (final path in <String>['../pubspec.yaml', 'pubspec.yaml']) {
      final content = File(path).readAsStringSync();
      expect(content, isNot(contains('zuraffa_browser_core')));
      expect(content, isNot(contains('zuraffa_browser_agent')));
    }

    passed.add('REQ-06');
    _pass('REQ-06', 'AI Agent & Browser Port Abstraction');
  });

  test('REQ-07: Native, FFI, WASM & OCR Re-exports', () {
    final surface = <Type>[
      native_pkg.FfiService,
      native_pkg.HtmlToMarkdownModule,
      native_pkg.OcrModule,
      native_pkg.TesseractModule,
      native_pkg.WasmModule,
    ];
    expect(surface, hasLength(5));
    // Verify IsolateComputePool remains unambiguously resolved — the commerce
    // umbrella hides it from its barrel, so it is referenced from native.dart.
    expect(native_pkg.IsolateComputePool, isNotNull);

    passed.add('REQ-07');
    _pass('REQ-07', 'Native, FFI, WASM & OCR Re-exports');
  });

  test('REQ-08: Testing Umbrella & Commerce Mock Fixtures', () async {
    expect(testing.ZfaWorldDifferentialGate, isNotNull);
    expect(testing.MockScenarioPolicy, core_testing.MockScenarioPolicy);

    final ctx = commerce.ZfaContext.root();

    // FakeGraphQLPort across all 5 MockScenarioPolicy states.
    for (final policy in core_testing.MockScenarioPolicy.values) {
      final port = testing.FakeGraphQLPort(policy: policy);
      final products = await commerce.VendureCommerce.create(port: port).catalog
          .products();
      final channel = await port.execute(_adminChannelQuery(), context: ctx);

      expect(port.count('products'), 1);
      expect(port.count('channels'), 1);
      expect(port.sent, hasLength(2));
      switch (policy) {
        case core_testing.MockScenarioPolicy.happyPath:
          expect(products.valueOrNull!.items, isNotEmpty);
          expect(channel.valueOrNull!.data!.code, isNotEmpty);
        case core_testing.MockScenarioPolicy.empty:
          expect(products.valueOrNull!.items, isEmpty);
          expect(channel.isErr || channel.valueOrNull!.data == null, isTrue);
        case core_testing.MockScenarioPolicy.failure:
          expect(products.errorOrNull, isA<commerce.NetworkFailure>());
          expect(channel.errorOrNull, isA<commerce.NetworkFailure>());
        case core_testing.MockScenarioPolicy.timeout:
          expect(products.errorOrNull, isA<commerce.TimeoutFailure>());
          expect(channel.errorOrNull, isA<commerce.TimeoutFailure>());
        case core_testing.MockScenarioPolicy.cancelled:
          expect(products.errorOrNull, isA<commerce.CancelledFailure>());
          expect(channel.errorOrNull, isA<commerce.CancelledFailure>());
      }
    }

    // MockVendureCommerce fromConfig mock-first vs live swap + all 5 policies.
    expect(
      testing.MockVendureCommerce.fromConfig(commerce.ZuraffaCommerceConfig()),
      isNotNull,
    );
    expect(
      testing.MockVendureCommerce.fromConfig(
        commerce.ZuraffaCommerceConfig(
          vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
        ),
      ),
      isNull,
    );

    final mockShop = testing.MockVendureCommerce();
    final catalog = await mockShop.commerce.catalog.products();
    expect(catalog.valueOrNull!.items, isNotEmpty);
    expect(mockShop.calls, isNotEmpty);

    mockShop.use(core_testing.MockScenarioPolicy.empty);
    expect(
      (await mockShop.commerce.catalog.products()).valueOrNull!.items,
      isEmpty,
    );

    mockShop.use(core_testing.MockScenarioPolicy.failure);
    expect(
      (await mockShop.commerce.catalog.products()).errorOrNull,
      isA<commerce.NetworkFailure>(),
    );

    mockShop.use(core_testing.MockScenarioPolicy.timeout);
    expect(
      (await mockShop.commerce.catalog.products()).errorOrNull,
      isA<commerce.TimeoutFailure>(),
    );

    mockShop.use(core_testing.MockScenarioPolicy.cancelled);
    expect(
      (await mockShop.commerce.catalog.products()).errorOrNull,
      isA<commerce.CancelledFailure>(),
    );

    passed.add('REQ-08');
    _pass('REQ-08', 'Testing Umbrella & Commerce Mock Fixtures');
  });

  test(
    'REQ-09: Showcase App Audit (coverage, markets, merge, isolation, X-Ray)',
    () async {
      // Coverage floor stays at 100.
      expect(File('coverage-floor.txt').readAsStringSync().trim(), '100');

      // 7-market RTL/currency formatting matrix.
      expect(MarketTable.demo.length, 7);
      expect(MarketTable.resolve('AE').isRtl, isTrue);
      expect(MarketTable.resolve('IL').isRtl, isTrue);
      expect(MarketTable.resolve('US').isRtl, isFalse);
      for (final market in MarketTable.demo.values) {
        final money = commerce.ZfaMoney(
          amountMinor: 12345,
          currencyCode: market.currencyCode,
        );
        final amount = formatMoney(money).split(' ').first;
        expect(
          formatMoneyForMarket(money, market),
          market.isRtl
              ? '${market.currencyCode} $amount'
              : '$amount ${market.currencyCode}',
        );
      }

      // Guest-cart merge idempotency & TenantStore namespace isolation.
      final root = commerce.ZfaStore(
        registry: commerce.ZfaTypeRegistry(<commerce.ZorphyEntityDescriptor>[
          CartMergeRecord.descriptor,
          CartLine.descriptor,
        ]),
      );
      final tenants = TenantStore(root);
      final shopperStore = tenants.scopeFor('shopper');
      final adminStore = tenants.scopeFor('admin');
      expect(shopperStore, isNot(same(adminStore)));

      final mergeService = CartMergeService(
        commerce.InMemoryZfaStore<CartMergeRecord>(
          store: root,
          descriptor: CartMergeRecord.descriptor,
        ),
      );
      final ctx = commerce.ZfaContext.root();
      final at = DateTime.utc(2026, 12, 27);
      CartLine line(String cartId, String variant, int qty) =>
          CartLine.fromTrusted(
            cartId: cartId,
            variantKey: variant,
            quantity: qty,
            unitPrice: const commerce.ZfaMoney(
              amountMinor: 1000,
              currencyCode: 'USD',
            ),
          );
      final first = await mergeService.merge(
        guestSessionId: 'g-1',
        customerId: 'c-1',
        now: at,
        guestLines: <CartLine>[line('guest', 'v1', 2)],
        customerLines: <CartLine>[line('shopper', 'v1', 3)],
        variantExists: (_) => true,
        context: ctx,
      );
      expect(first.valueOrNull!.record.outcome, 'merged');
      expect(first.valueOrNull!.merged.single.quantity, 5);

      final repeat = await mergeService.merge(
        guestSessionId: 'g-1',
        customerId: 'c-1',
        now: at,
        guestLines: <CartLine>[line('guest', 'v1', 9)],
        customerLines: first.valueOrNull!.merged,
        variantExists: (_) => true,
        context: ctx,
      );
      expect(repeat.valueOrNull!.record.outcome, 'alreadyMerged');

      // X-Ray seam: install over a booted commerce kernel, describe, uninstall.
      // Release-mode tree-shaking of the extension bridge is pinned by the
      // live AOT guard (test/xray/live_xray_e2e_test.dart).
      final booted = await commerce.ZuraffaBootstrap.run(
        descriptors: <commerce.ZorphyEntityDescriptor>[Order.descriptor],
        modules: const <commerce.ZfaModule>[],
        persistence: const commerce.ZfaPersistenceDescriptor.inMemory(),
      );
      expect(booted.errorOrNull, isNull);
      zfaXrayInstall(
        container: booted.valueOrNull!.container,
        navigation: const _FakeNavigation(),
      );
      expect(jsonDecode(zfaXrayDescribeJson()), isNotNull);
      zfaXrayUninstall();
      final afterUninstall =
          jsonDecode(zfaXrayDescribeJson()) as Map<String, Object?>;
      expect(
        (afterUninstall['failure'] as Map<String, Object?>)['code'],
        'xray.not-installed',
      );

      passed.add('REQ-09');
      _pass('REQ-09', 'Showcase App Audit');
    },
  );

  test('REQ-10: Companion TUI CLI & Pub.dev Hygiene', () async {
    final orders = commerce.InMemoryZfaStore<Order>(
      store: commerce.ZfaStore(
        registry: commerce.ZfaTypeRegistry(<commerce.ZorphyEntityDescriptor>[
          Order.descriptor,
        ]),
      ),
      descriptor: Order.descriptor,
    );
    final flags = <String, bool>{'checkout_v2': false};
    final commands = ConsoleCommands(
      orders: orders,
      flagEnabled: (flag) => flags[flag] ?? false,
      setFlag: (flag, enabled) async {
        flags[flag] = enabled;
        return commerce.Ok(enabled);
      },
      queueDepths: () async => (wal: 1, outbox: 2),
    );

    final helpOut = StringBuffer();
    expect(await runCli(const ['--help'], commands, helpOut), 64);
    expect(helpOut.toString(), contains('usage: commerce_tui'));

    final queuesOut = StringBuffer();
    expect(await runCli(const ['queues'], commands, queuesOut), 0);
    expect(queuesOut.toString(), contains('wal=1 outbox=2'));

    final flagOut = StringBuffer();
    expect(
      await runCli(const ['flags', 'toggle', 'checkout_v2'], commands, flagOut),
      0,
    );
    expect(flagOut.toString(), contains('checkout_v2=true'));

    final cliHelp = await Process.run(
      'dart',
      const <String>['run', 'bin/commerce_tui.dart', '--help'],
      workingDirectory: Directory.current.path,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    expect(cliHelp.exitCode, 64);
    expect(
      '${cliHelp.stdout}${cliHelp.stderr}',
      contains('usage: commerce_tui'),
    );

    final cliQueues = await Process.run(
      'dart',
      const <String>['run', 'bin/commerce_tui.dart', 'queues'],
      workingDirectory: Directory.current.path,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    expect(cliQueues.exitCode, 0);
    expect(cliQueues.stdout, contains('wal=0 outbox=0'));

    // Manifest hygiene on both published root pubspec.yaml and example/pubspec.yaml.
    const banned = <String>[
      'go_router',
      'get_it',
      'provider',
      'hive_ce',
      'hive_ce_generator',
      'json_serializable',
      'zuraffa_inappwebview',
    ];
    for (final path in <String>['../pubspec.yaml', 'pubspec.yaml']) {
      final manifest = File(path).readAsStringSync();
      expect(manifest, isNot(contains('dependency_overrides:')), reason: path);
      expect(manifest, isNot(contains('pub.zuzu.dev')), reason: path);
      for (final name in banned) {
        expect(
          manifest,
          isNot(
            contains(RegExp('^\\s+${RegExp.escape(name)}:', multiLine: true)),
          ),
          reason: '$name is banned in $path',
        );
      }
    }

    passed.add('REQ-10');
    _pass('REQ-10', 'Companion TUI CLI & Pub.dev Hygiene');
  }, timeout: const Timeout(Duration(minutes: 2)));
}

/// A static navigation port for the seam smoke: the describe probe reads the
/// current location, every navigation answers ok without moving it.
final class _FakeNavigation implements commerce.ZfaNavigationPort {
  const _FakeNavigation();

  @override
  commerce.ZfaRouteState get currentState => const commerce.ZfaRouteState(
    location: '/home',
    path: '/home',
    matchedLocation: '/home',
  );

  @override
  Stream<commerce.ZfaRouteState> get stateStream =>
      const Stream<commerce.ZfaRouteState>.empty();

  @override
  List<commerce.ZfaRouteState> get windowStates => <commerce.ZfaRouteState>[
    currentState,
  ];

  @override
  Future<commerce.Result<void, commerce.AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required commerce.ZfaContext context,
  }) => Future<commerce.Result<void, commerce.AppFailure>>.value(
    const commerce.Result<void, commerce.AppFailure>.ok(null),
  );

  @override
  Future<commerce.Result<void, commerce.AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required commerce.ZfaContext context,
  }) => goNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    context: context,
  );

  @override
  Future<commerce.Result<void, commerce.AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required commerce.ZfaContext context,
  }) => goNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    context: context,
  );

  @override
  Future<commerce.Result<void, commerce.AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required commerce.ZfaContext context,
  }) => goNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    context: context,
  );

  @override
  Future<commerce.Result<void, commerce.AppFailure>> openDeepLink(
    Uri uri, {
    required commerce.ZfaContext context,
  }) => goNamed(uri.path, context: context);

  @override
  Future<commerce.Result<void, commerce.AppFailure>> pop(
    commerce.ZfaContext context,
  ) => Future<commerce.Result<void, commerce.AppFailure>>.value(
    const commerce.Result<void, commerce.AppFailure>.ok(null),
  );

  @override
  Future<void> dispose() async {}
}
