import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_bundle.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// A transport that holds every request until the test releases it, so two
/// concurrent calls really overlap.
final class _HeldTransport implements GraphqlTransport {
  final List<Completer<Result<GraphqlWireResponse, AppFailure>>> pending =
      <Completer<Result<GraphqlWireResponse, AppFailure>>>[];
  int sends = 0;

  @override
  Future<Result<GraphqlWireResponse, AppFailure>> send(
    GraphqlRequest request, {
    required ZfaContext context,
  }) {
    sends++;
    final completer = Completer<Result<GraphqlWireResponse, AppFailure>>();
    pending.add(completer);
    return completer.future;
  }

  @override
  Stream<Result<GraphqlWireResponse, AppFailure>> subscribe(
    GraphqlRequest request, {
    required ZfaContext context,
  }) => const Stream<Result<GraphqlWireResponse, AppFailure>>.empty();

  @override
  Future<void> close() async {}

  void release(Result<GraphqlWireResponse, AppFailure> result) {
    for (final completer in pending) {
      if (!completer.isCompleted) completer.complete(result);
    }
  }
}

void main() {
  final context = ZfaContext.root();
  final scripted = GraphqlWireResponse.fromJson(<String, Object?>{
    'data': <String, Object?>{'ok': true},
  }).getOrThrow();
  final query = GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
    document: '{ __typename }',
    decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
  );
  final mutation = GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
    document: 'mutation { ping }',
    kind: GraphqlOperationKind.mutation,
    decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
  );

  Future<(GraphqlPort, ZuraffaCommerceBundle)> boot(
    _HeldTransport transport,
  ) async {
    final bundle = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(
        vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
      ),
      graphqlTransport: transport,
    );
    expect(await bundle.start(context), isA<Ok<void, AppFailure>>());
    return ((bundle.modules.whereType<GraphqlModule>().single).port, bundle);
  }

  test('two concurrent identical queries share one transport send', () async {
    final transport = _HeldTransport();
    final (port, bundle) = await boot(transport);

    final first = port.execute(query, context: context);
    final second = port.execute(query, context: context);
    await Future<void>.delayed(Duration.zero);

    expect(transport.sends, 1, reason: 'identical idempotent calls dedupe');
    transport.release(Ok<GraphqlWireResponse, AppFailure>(scripted));
    expect(
      await first,
      isA<Ok<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
    );
    expect(
      await second,
      isA<Ok<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
    );

    await bundle.stop();
  });

  test('two concurrent mutations are never deduped', () async {
    final transport = _HeldTransport();
    final (port, bundle) = await boot(transport);

    final first = port.execute(mutation, context: context);
    final second = port.execute(mutation, context: context);
    await Future<void>.delayed(Duration.zero);

    expect(transport.sends, 2, reason: 'a mutation is not replay-safe');
    transport.release(Ok<GraphqlWireResponse, AppFailure>(scripted));
    await first;
    await second;

    await bundle.stop();
  });
}
