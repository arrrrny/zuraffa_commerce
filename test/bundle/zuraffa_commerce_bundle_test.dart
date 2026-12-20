import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/src/bundle/fake_graphql_transport.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_bundle.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

final class _ThrowingModule extends ZfaModule {
  _ThrowingModule(this.name, {this.events});

  final String name;
  final List<String>? events;

  @override
  String get id => name;

  @override
  Future<void> stop() async {
    events?.add('stop:$name');
    throw StateError('teardown exploded');
  }
}

final class _RecordingModule extends ZfaModule {
  _RecordingModule(this.name, {this.startResult, this.events});

  final String name;
  final Result<void, AppFailure>? startResult;
  final List<String>? events;

  @override
  String get id => name;

  @override
  void registerDescriptors(ZfaTypeRegistry registry) =>
      events?.add('register:$name');

  @override
  void configure(ZfaBootstrapBuilder builder) => events?.add('configure:$name');

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    events?.add('start:$name');
    return startResult ?? const Ok<void, AppFailure>(null);
  }

  @override
  Future<void> stop() async => events?.add('stop:$name');
}

final class _FakeObjectStorage implements ObjectStoragePort {
  @override
  String get id => 'fake';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final context = ZfaContext.root();

  test('the bundle id and dependency set name its children', () {
    final bundle = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());

    expect(bundle.id, 'zuraffa_commerce');
    expect(
      bundle.dependsOn,
      isNot(contains('zuraffa_graphql')),
      reason: 'aggregated children are internal, not separately registered',
    );
    expect(bundle.modules.map((module) => module.id), <String>[
      'zuraffa_session',
      'zuraffa_subscriptions',
      'zuraffa_purchase',
      'zuraffa_auth',
      'zuraffa_permissions',
      'zuraffa_notifications',
      'zuraffa_storage',
      'zuraffa_messaging',
      'zuraffa_file_picker',
      'zuraffa_graphql',
    ]);
  });

  test('the ten platform/storage/ops packages are wired as children', () {
    final bundle = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());

    expect(
      bundle.modules.map((module) => module.id),
      containsAll(<String>[
        'zuraffa_auth',
        'zuraffa_session',
        'zuraffa_purchase',
        'zuraffa_subscriptions',
        'zuraffa_storage',
        'zuraffa_permissions',
        'zuraffa_notifications',
        'zuraffa_messaging',
        'zuraffa_file_picker',
      ]),
    );
    // The MinIO seam is the storage module's ObjectStoragePort.
    expect(
      bundle.modules.whereType<StorageModule>().single.objectStorage,
      isNull,
    );
    final port = _FakeObjectStorage();
    final withPort = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      objectStorage: port,
    );
    expect(
      withPort.modules.whereType<StorageModule>().single.objectStorage,
      same(port),
    );
  });

  test('an injected capability module is part of the default composition', () {
    final auth = AuthModule();
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      auth: auth,
    );

    expect(bundle.modules, contains(same(auth)));
  });

  test('children replaces the default composition', () {
    final auth = AuthModule();
    final custom = _RecordingModule('custom');
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      children: <ZfaModule>[custom],
      auth: auth,
    );

    expect(bundle.modules, <ZfaModule>[custom]);
  });

  test('stop removes the default session store directory', () async {
    final bundle = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());
    final storeDir = bundle.modules.whereType<SessionModule>().single.storeDir;

    expect(storeDir.existsSync(), isTrue);

    await bundle.stop();

    expect(storeDir.existsSync(), isFalse);
  });

  test('stop keeps a caller-supplied session store directory', () async {
    final supplied = Directory.systemTemp.createTempSync('sessions_test_');
    addTearDown(() async {
      if (supplied.existsSync()) await supplied.delete(recursive: true);
    });
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      sessionStoreDir: supplied,
    );

    expect(
      bundle.modules.whereType<SessionModule>().single.storeDir,
      same(supplied),
    );

    await bundle.stop();

    expect(supplied.existsSync(), isTrue);
  });

  test('a sibling dependency is internal, never in the bundle dependsOn', () {
    final bundle = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());

    // auth depends on session and notifications on permissions; both modules
    // are composed inside the bundle.
    expect(bundle.dependsOn, isNot(contains('zuraffa_session')));
    expect(bundle.dependsOn, isNot(contains('zuraffa_permissions')));
    expect(bundle.dependsOn, isNot(contains('zuraffa_subscriptions')));
  });

  test('registerDescriptors forwards to every child in start order', () {
    final events = <String>[];
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      children: <ZfaModule>[
        _RecordingModule('a', events: events),
        _RecordingModule('b', events: events),
      ],
    );

    bundle.registerDescriptors(ZfaTypeRegistry());

    expect(events, <String>['register:a', 'register:b']);
  });

  test('configure forwards to every child in start order', () {
    final events = <String>[];
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      children: <ZfaModule>[
        _RecordingModule('a', events: events),
        _RecordingModule('b', events: events),
      ],
    );

    bundle.configure(ZfaBootstrapBuilder());

    expect(events, <String>['configure:a', 'configure:b']);
  });

  test('start short-circuits on the first child failure', () async {
    final events = <String>[];
    final failure = AppFailure.notFound(message: 'missing dependency');
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      children: <ZfaModule>[
        _RecordingModule('ok', events: events),
        _RecordingModule('failing', events: events, startResult: Err(failure)),
        _RecordingModule('after', events: events),
      ],
    );

    final result = await bundle.start(context);

    expect(result, isA<Err<void, AppFailure>>());
    expect((result as Err<void, AppFailure>).failure, same(failure));
    expect(events, <String>['start:ok', 'start:failing']);
  });

  test('stop runs in reverse order and is idempotent', () async {
    final events = <String>[];
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      children: <ZfaModule>[
        _RecordingModule('a', events: events),
        _RecordingModule('b', events: events),
      ],
    );

    await bundle.stop();
    await bundle.stop();

    expect(events, <String>['stop:b', 'stop:a']);
  });

  test('the live config swaps only the GraphQL transport', () {
    final mock = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());
    final endpoint = Uri.parse('https://shop.example/shop-api');
    final live = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(vendureEndpoint: endpoint),
    );

    expect(mock.graphqlTransport, isA<FakeGraphqlTransport>());
    expect(live.graphqlTransport, isA<HttpGraphqlTransport>());
    expect((live.graphqlTransport as HttpGraphqlTransport).endpoint, endpoint);
    expect(
      live.modules.map((module) => module.id),
      mock.modules.map((module) => module.id),
    );
  });

  test('stop tolerates a throwing child and still stops the rest', () async {
    final events = <String>[];
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(),
      children: <ZfaModule>[
        _RecordingModule('a', events: events),
        _ThrowingModule('boom', events: events),
        _RecordingModule('c', events: events),
      ],
    );

    await bundle.stop();

    expect(events, <String>['stop:c', 'stop:boom', 'stop:a']);
  });

  test('start refuses an invalid live endpoint with a typed failure', () async {
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(vendureEndpoint: Uri.parse('shop-api')),
      graphqlTransport: FakeGraphqlTransport(),
    );

    final result = await bundle.start(ZfaContext.root());

    expect(result, isA<Err<void, AppFailure>>());
  });
}
