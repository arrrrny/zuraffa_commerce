import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  VendureConfig config({String? apiKey, String? channelToken}) => VendureConfig(
    endpoint: 'https://commerce.zuraffa.com/shop-api',
    apiKey: apiKey,
    channelToken: channelToken,
  );

  test('U11 the API key is sent in the vendure-api-key header', () async {
    final interceptor = VendureChannelInterceptor(
      config: config(apiKey: 'id:secret'),
    );

    final headers = await interceptor.headersFor(ZfaContext.root());

    expect(headers['vendure-api-key'], 'id:secret');
  });

  test('U12 no configured key means no API-key header', () async {
    final interceptor = VendureChannelInterceptor(config: config());

    final headers = await interceptor.headersFor(ZfaContext.root());

    expect(headers.containsKey('vendure-api-key'), isFalse);
  });

  test('U13 the channel token is sent when configured', () async {
    final interceptor = VendureChannelInterceptor(
      config: config(channelToken: 'channel-1'),
    );

    final headers = await interceptor.headersFor(ZfaContext.root());

    expect(headers['vendure-token'], 'channel-1');
  });

  test('U14 a custom key header name is honoured', () async {
    final interceptor = VendureChannelInterceptor(
      config: VendureConfig(
        endpoint: 'https://commerce.zuraffa.com/shop-api',
        apiKey: 'id:secret',
        apiKeyHeaderKey: 'X-Custom-Key',
      ),
    );

    final headers = await interceptor.headersFor(ZfaContext.root());

    expect(headers['X-Custom-Key'], 'id:secret');
    expect(headers.containsKey('vendure-api-key'), isFalse);
  });
}
