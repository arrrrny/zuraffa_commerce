import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  VendureSessionInterceptor interceptor({
    VendureMemoryCredentialProvider? store,
  }) => VendureSessionInterceptor(
    credentialStore: store ?? VendureMemoryCredentialProvider(),
    owner: Object(),
  );

  test(
    'S15 a captured rotated token is published in the session state',
    () async {
      final session = interceptor();

      final captured = await session.capture(<String, String>{
        'vendure-auth-token': 'tok-1',
      });

      expect(captured.errorOrNull, isNull);
      expect(session.authToken, 'tok-1');
    },
  );

  test('S16 restore loads the persisted token', () async {
    final store = VendureMemoryCredentialProvider(<String, String>{
      'vendure.authToken': 'tok-2',
    });
    final session = interceptor(store: store);

    await session.restore();

    expect(session.authToken, 'tok-2');
  });

  test('S17 clear removes the token from state and store', () async {
    final store = VendureMemoryCredentialProvider(<String, String>{
      'vendure.authToken': 'tok-3',
    });
    final session = interceptor(store: store);
    await session.restore();

    await session.clear();

    expect(session.authToken, isNull);
    expect((await store.read('vendure.authToken')).valueOrNull, isNull);
  });

  test('S18 a header without the token leaves the session unchanged', () async {
    final session = interceptor();

    await session.capture(<String, String>{'x-other': 'value'});

    expect(session.authToken, isNull);
  });

  test(
    'U19 intercept attaches the session token and captures its rotation',
    () async {
      final session = interceptor();
      await session.capture(<String, String>{'vendure-auth-token': 'tok-1'});
      Map<String, String>? seen;

      final result = await session.intercept(
        const VendureRequest(
          kind: VendureOperationKind.query,
          document: '{ ping }',
        ),
        ZfaContext.root(),
        (input, context) async {
          seen = input.headers;
          return const Ok<VendureResponse, AppFailure>(
            VendureResponse(
              data: <String, Object?>{},
              errors: <VendureGraphqlError>[],
              headers: <String, String>{'vendure-auth-token': 'tok-2'},
              statusCode: 200,
            ),
          );
        },
      );

      expect(seen?['Authorization'], 'Bearer tok-1');
      expect(result.errorOrNull, isNull);
      expect(session.authToken, 'tok-2');
    },
  );
}
