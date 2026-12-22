import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/src/bundle/fake_graphql_transport.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

void main() {
  final context = ZfaContext.root();
  const request = GraphqlRequest(document: '{ __typename }');

  test('send without a scripted response answers a typed Err', () async {
    final transport = FakeGraphqlTransport();

    final result = await transport.send(request, context: context);

    expect(result, isA<Err<GraphqlWireResponse, AppFailure>>());
    expect(transport.sends, 1);
  });

  test('send returns the scripted response', () async {
    final scripted = GraphqlWireResponse.fromJson(<String, Object?>{
      'data': <String, Object?>{'ok': true},
    }).getOrThrow();
    final transport = FakeGraphqlTransport(
      response: Ok<GraphqlWireResponse, AppFailure>(scripted),
    );

    final result = await transport.send(request, context: context);

    expect(result, isA<Ok<GraphqlWireResponse, AppFailure>>());
    expect(
      (result as Ok<GraphqlWireResponse, AppFailure>).value,
      same(scripted),
    );
  });

  test('subscribe yields one event from the scripted response', () async {
    final scripted = GraphqlWireResponse.fromJson(<String, Object?>{
      'data': <String, Object?>{'ok': true},
    }).getOrThrow();
    final transport = FakeGraphqlTransport(
      response: Ok<GraphqlWireResponse, AppFailure>(scripted),
    );

    final events = await transport
        .subscribe(request, context: context)
        .toList();

    expect(events, hasLength(1));
    expect(events.single, isA<Ok<GraphqlWireResponse, AppFailure>>());
    expect(transport.sends, 1);
  });

  test('close is idempotent', () async {
    final transport = FakeGraphqlTransport();

    expect(transport.isClosed, isFalse);
    await transport.close();
    await transport.close();

    expect(transport.isClosed, isTrue);
  });
}
