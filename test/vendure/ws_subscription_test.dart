import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  late HttpServer server;
  var behavior = 'next';

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.transform(WebSocketTransformer()).listen((socket) {
      socket.listen((raw) {
        final message = jsonDecode(raw as String) as Map<String, Object?>;
        switch (message['type']) {
          case 'connection_init':
            socket.add(jsonEncode(<String, Object?>{'type': 'connection_ack'}));
          case 'subscribe':
            if (behavior == 'error') {
              socket.add(
                jsonEncode(<String, Object?>{
                  'id': message['id'],
                  'type': 'error',
                  'payload': <Object?>[
                    <String, Object?>{'message': 'subscription boom'},
                  ],
                }),
              );
              return;
            }
            socket
              ..add(
                jsonEncode(<String, Object?>{
                  'id': message['id'],
                  'type': 'next',
                  'payload': <String, Object?>{
                    'data': <String, Object?>{'tick': 1},
                  },
                }),
              )
              ..add(
                jsonEncode(<String, Object?>{
                  'id': message['id'],
                  'type': 'complete',
                }),
              );
        }
      });
    });
  });

  tearDown(() async {
    await server.close(force: true);
  });

  test('WS19 a subscription streams each server event and completes',
      () async {
    final transport = WsGraphqlTransport(
      endpoint: Uri.parse('ws://127.0.0.1:${server.port}/graphql'),
    );

    final events = await transport
        .subscribe(
          const GraphqlRequest(document: 'subscription { tick }'),
          context: ZfaContext.root(),
        )
        .toList();

    expect(events, hasLength(1));
    expect(events.single.errorOrNull, isNull);
    expect(events.single.valueOrNull?.data?['tick'], 1);
    await transport.close();
  });

  test('U20 a subscription error message is a typed failure', () async {
    behavior = 'error';
    final transport = WsGraphqlTransport(
      endpoint: Uri.parse('ws://127.0.0.1:${server.port}/graphql'),
    );

    final events = await transport
        .subscribe(
          const GraphqlRequest(document: 'subscription { tick }'),
          context: ZfaContext.root(),
        )
        .toList();

    expect(events, hasLength(1));
    expect(events.single.errorOrNull, isA<AppFailure>());
    await transport.close();
  });
}
