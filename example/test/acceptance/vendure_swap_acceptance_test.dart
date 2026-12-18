import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart';

void main() {
  late HttpServer server;
  late List<String> received;
  late Completer<void> requestReceived;

  setUp(() async {
    received = <String>[];
    requestReceived = Completer<void>();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      received.add(request.uri.toString());
      if (!requestReceived.isCompleted) requestReceived.complete();
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write('{"data":{"ping":"pong"}}');
      await request.response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
  });

  GraphqlRequest ping() => const GraphqlRequest(document: '{ ping }');

  Uri stubEndpoint() =>
      Uri.parse('http://127.0.0.1:${server.port}/graphql');

  group('Vendure endpoint swap', () {
    test('U5 the transport targets the configured endpoint', () async {
      final bundle = ZuraffaCommerceBundle(
        config: ZuraffaCommerceConfig(vendureEndpoint: stubEndpoint()),
      );

      await bundle.graphqlTransport.send(ping(), context: ZfaContext.root());
      await requestReceived.future;

      expect(received, isNotEmpty);
      expect(received.single, contains('/graphql'));
      await bundle.graphqlTransport.close();
    });

    test('U6 the unreachable-endpoint failure names the endpoint', () async {
      final endpoint = Uri.parse('http://127.0.0.1:1/graphql');
      final bundle = ZuraffaCommerceBundle(
        config: ZuraffaCommerceConfig(vendureEndpoint: endpoint),
      );

      final result = await bundle.graphqlTransport.send(ping(), context: ZfaContext.root());

      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull!.message, contains('127.0.0.1'));
      await bundle.graphqlTransport.close();
    });

    test('U7 the mock config makes no network call and repeats identically',
        () async {
      final bundle = ZuraffaCommerceBundle(
        config: const ZuraffaCommerceConfig(),
      );

      final first = await bundle.graphqlTransport.send(ping(), context: ZfaContext.root());
      final second = await bundle.graphqlTransport.send(ping(), context: ZfaContext.root());

      expect(received, isEmpty);
      expect(first.toString(), second.toString());
      await bundle.graphqlTransport.close();
    });
  });
}
