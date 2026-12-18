import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  final endpoint = Platform.environment['VENDURE_ENDPOINT'];
  final apiKey = Platform.environment['VENDURE_API_KEY'];
  final skip = endpoint == null || apiKey == null
      ? 'set VENDURE_ENDPOINT and VENDURE_API_KEY to run the live Vendure checks'
      : null;

  group('live Vendure', () {
    test('the Shop API answers the active channel', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        // Vendure's APIKeyStrategy reads the standard bearer header.
        defaultHeaders: <String, String>{
          'authorization': 'Bearer $apiKey',
        },
      );

      final result = await transport.send(
        const GraphqlRequest(
          document: '{ activeChannel { code defaultCurrencyCode } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.data?['activeChannel'], isA<Map>());
    }, skip: skip);

    test('products paginate through the shop API', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{
          'authorization': 'Bearer $apiKey',
        },
      );

      final result = await transport.send(
        const GraphqlRequest(
          document:
              '{ products(options: { take: 2 }) { totalItems items { name slug } } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      final products = result.valueOrNull?.data?['products'];
      expect(products, isA<Map>());
    }, skip: skip);
  });
}
