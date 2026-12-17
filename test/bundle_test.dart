import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/src/bundle/fake_graphql_transport.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_bundle.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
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
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    events?.add('start:$name');
    return startResult ?? const Ok<void, AppFailure>(null);
  }

  @override
  Future<void> stop() async => events?.add('stop:$name');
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
      'zuraffa_graphql',
    ]);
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

  test('concurrent identical queries coalesce before the transport', () async {
    final transport = FakeGraphqlTransport();
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(
        vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
      ),
      graphqlTransport: transport,
    );
    final context = ZfaContext.root();
    expect(await bundle.start(context), isA<Ok<void, AppFailure>>());

    final module = bundle.modules.single as GraphqlModule;
    final operation =
        GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
          document: '{ __typename }',
          decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
        );
    final first = module.port.execute(operation, context: context);
    final second = module.port.execute(operation, context: context);
    await Future.wait(<Future<Object?>>[first, second]);

    expect(transport.sends, 1, reason: 'the in-flight duplicate coalesced');
    await bundle.stop();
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
