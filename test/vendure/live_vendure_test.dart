import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../support/vendure_live_auth.dart';

void main() {
  final endpoint = Platform.environment['VENDURE_ENDPOINT'];
  final apiKey = Platform.environment['VENDURE_API_KEY'];
  final skip = endpoint == null || apiKey == null
      ? 'set VENDURE_ENDPOINT and VENDURE_API_KEY to run the live Vendure checks'
      : null;
  // The facade cart mutation needs no API key: the Shop API serves the
  // default channel anonymously, so this check stays runnable when only the
  // endpoint is exported (issue #86).
  final facadeSkip = endpoint == null
      ? 'set VENDURE_ENDPOINT to run the live Vendure checks'
      : null;

  /// Retries the origin's transient gateway errors (502/503/530, the site's
  /// proxy flaps). Anything else is returned as-is, so a real failure still
  /// fails the test.
  Future<Result<T, AppFailure>> retryOnFlake<T>(
    Future<Result<T, AppFailure>> Function() send,
  ) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final result = await send();
      final failure = result.errorOrNull;
      if (failure is NetworkFailure &&
          const <int?>{502, 503, 530}.contains(failure.statusCode)) {
        continue;
      }
      return result;
    }
    return send();
  }

  group('live Vendure', () {
    test('the Shop API answers the active channel', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        // The API key travels in the vendure-api-key header (the SDK's
        // default VendureConfig.apiKeyHeaderKey).
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(
          document: '{ activeChannel { code defaultCurrencyCode } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(
        result.valueOrNull?.data?['activeChannel'],
        isA<Map<String, Object?>>(),
      );
    }, skip: skip);

    test('products paginate through the shop API', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(
          document: '{ products(options: { take: 2 }) { totalItems items { name slug } } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      final products = result.valueOrNull?.data?['products'];
      expect(products, isA<Map<String, Object?>>());
    }, skip: skip);

    test('a variable-driven product lookup answers a product', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );
      final listing = await transport.send(
        const GraphqlRequest(
          document: '{ products(options: { take: 1 }) { items { slug } } }',
        ),
        context: ZfaContext.root(),
      );
      final slug =
          ((listing.valueOrNull?.data?['products']
                          as Map<String, Object?>?)?['items']
                      as List?)
                  ?.cast<Map<String, Object?>>()
                  .first['slug']
              as String?;
      final result = await retryOnFlake(
        () => transport.send(
          GraphqlRequest(
            document:
                r'query($slug: String!) { product(slug: $slug) { name } }',
            variables: <String, Object?>{'slug': slug},
          ),
          context: ZfaContext.root(),
        ),
      );
      await transport.close();

      expect(slug, isNotNull);
      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.data?['product'], isA<Map<String, Object?>>());
    }, skip: skip);

    // SIDE EFFECT: this mutates the live shop - addItemToOrder creates a real
    // anonymous active order with one line, and it cannot be cleaned up here:
    // the anonymous order lives on the session cookie, while the raw transport
    // keeps no cookie jar (see the note before the error-envelope test, issue
    // #22). It only runs when VENDURE_ENDPOINT/VENDURE_API_KEY are exported,
    // never in CI.
    test('a cart mutation creates an active order with a line', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );
      final listing = await transport.send(
        const GraphqlRequest(
          document: '{ products(options: { take: 1 }) { items { variants { id } } } }',
        ),
        context: ZfaContext.root(),
      );
      final variantId =
          (((listing.valueOrNull?.data?['products']
                                  as Map<String, Object?>?)?['items']
                              as List?)
                          ?.cast<Map<String, Object?>>()
                          .first['variants']
                      as List?)
                  ?.cast<Map<String, Object?>>()
                  .first['id']
              as String?;
      expect(listing.errorOrNull, isNull, reason: '${listing.errorOrNull}');
      expect(variantId, isNotNull);
      final result = await transport.send(
        GraphqlRequest(
          document: r'mutation($id: ID!) { addItemToOrder(productVariantId: $id, quantity: 1) { __typename ... on Order { id lines { quantity } } ... on ErrorResult { errorCode } } }',
          variables: <String, Object?>{'id': variantId},
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(
        result.valueOrNull?.data?['addItemToOrder'],
        isA<Map<String, Object?>>(),
      );
    }, skip: skip);

    // The same cart mutation through the commerce facade (issue #22): the
    // facade owns the session and decodes the Order/ErrorResult union, so this
    // covers the facade path against the live server. SIDE EFFECT: like the
    // raw mutation above, it creates a real anonymous active order and cannot
    // be cleaned up here.
    test('the commerce facade adds a variant to the cart', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': ?apiKey},
      );
      final listing = await transport.send(
        const GraphqlRequest(
          document: '{ products(options: { take: 1 }) { items { variants { id } } } }',
        ),
        context: ZfaContext.root(),
      );
      final variantId =
          (((listing.valueOrNull?.data?['products']
                                  as Map<String, Object?>?)?['items']
                              as List?)
                          ?.cast<Map<String, Object?>>()
                          .first['variants']
                      as List?)
                  ?.cast<Map<String, Object?>>()
                  .first['id']
              as String?;
      expect(listing.errorOrNull, isNull, reason: '${listing.errorOrNull}');
      expect(variantId, isNotNull);
      final commerce = VendureCommerce.create(
        port: GraphqlClient(transport: transport),
      );
      final outcome = await commerce.order.addVariant(
        variantId!,
        1,
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(
        outcome,
        isA<VendureApplied<Order>>(),
        reason: outcome is VendureRejected<Order>
            ? '${outcome.failure}'
            : '$outcome',
      );
    }, skip: facadeSkip);

    // adjustOrderLine/removeOrderLine act on the session's active order. The
    // raw transport keeps no session (dart:io has no cookie jar), and replaying
    // the response token and Set-Cookie did not restore it - the session-aware
    // client (VendureSessionInterceptor) is required. Tracked in issue #22.
    test('an invalid field answers an errors envelope, not a crash', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(document: '{ noSuchFieldOnChannel }'),
        context: ZfaContext.root(),
      );
      await transport.close();

      // Vendure answers an invalid document either as an errors envelope
      // (200) or as a non-2xx status the transport maps to a typed failure.
      expect(
        result.errorOrNull != null ||
            (result.valueOrNull?.errors.isNotEmpty ?? false),
        isTrue,
        reason: 'expected a typed failure or an errors envelope',
      );
    }, skip: skip);

    test('collections list through the shop API', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(
          document: '{ collections(options: { take: 2 }) { totalItems items { name slug } } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(
        result.valueOrNull?.data?['collections'],
        isA<Map<String, Object?>>(),
      );
    }, skip: skip);

    test('the active channel exposes its currency codes', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(
          document: '{ activeChannel { availableCurrencyCodes } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(
        (result.valueOrNull?.data?['activeChannel']
            as Map<String, Object?>?)?['availableCurrencyCodes'],
        isA<List<Object?>>(),
      );
    }, skip: skip);

    test('search answers products through the shop API', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(
          document: '{ search(input: { take: 2 }) { totalItems items { productName } } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.data?['search'], isA<Map<String, Object?>>());
    }, skip: skip);

    test('facets list through the shop API', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(
          document: '{ facets(options: { take: 2 }) { totalItems items { name code } } }',
        ),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.data?['facets'], isA<Map<String, Object?>>());
    }, skip: skip);

    test('countries list through the shop API', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );

      final result = await transport.send(
        const GraphqlRequest(document: '{ availableCountries { code name } }'),
        context: ZfaContext.root(),
      );
      await transport.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      final countries =
          result.valueOrNull?.data?['availableCountries'] as List?;
      expect(countries, isNotEmpty);
      expect((countries!.first as Map)['code'], isA<String>());
    }, skip: skip);

    test('search with a term variable answers live results', () async {
      final transport = HttpGraphqlTransport(
        endpoint: Uri.parse(endpoint!),
        defaultHeaders: <String, String>{'vendure-api-key': apiKey!},
      );
      final listing = await retryOnFlake(
        () => transport.send(
          const GraphqlRequest(
            document: '{ products(options: { take: 1 }) { items { name } } }',
          ),
          context: ZfaContext.root(),
        ),
      );
      final name =
          ((listing.valueOrNull?.data?['products']
                          as Map<String, Object?>?)?['items']
                      as List<Object?>?)
                  ?.cast<Map<String, Object?>>()
                  .first['name']
              as String?;
      final result = await retryOnFlake(
        () => transport.send(
          GraphqlRequest(
            document: r'query($term: String!) { search(input: { term: $term, take: 2 }) { totalItems } }',
            variables: <String, Object?>{'term': name},
          ),
          context: ZfaContext.root(),
        ),
      );
      await transport.close();

      expect(name, isNotNull);
      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.data?['search'], isA<Map<String, Object?>>());
    }, skip: skip);
  });

  test('the public Shop API answers without any auth', () async {
    final transport = HttpGraphqlTransport(endpoint: Uri.parse(endpoint!));

    final result = await retryOnFlake(
      () => transport.send(
        const GraphqlRequest(
          document: '{ products(options: { take: 3 }) { totalItems items { name slug } } }',
        ),
        context: ZfaContext.root(),
      ),
    );
    await transport.close();

    expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
    final products =
        result.valueOrNull?.data?['products'] as Map<String, Object?>?;
    expect(products?['totalItems'], isA<int>());
    expect(products?['items'], isA<List<Object?>>());
  }, skip: skip);

  test('an admin login token authenticates the Shop API', () async {
    final username = Platform.environment['VENDURE_ADMIN_USERNAME'];
    final password = Platform.environment['VENDURE_ADMIN_PASSWORD'];
    if (username == null || password == null) {
      markTestSkipped(
        'set VENDURE_ADMIN_USERNAME and VENDURE_ADMIN_PASSWORD to run the admin login check',
      );
      return;
    }

    final admin = HttpGraphqlTransport(
      endpoint: Uri.parse(endpoint!).replace(path: '/admin-api'),
    );
    final login = await retryOnFlake(
      () => admin.send(
        GraphqlRequest(
          document: r'mutation($u: String!, $p: String!) { login(username: $u, password: $p) { __typename ... on CurrentUser { identifier } ... on ErrorResult { errorCode } } }',
          variables: <String, Object?>{'u': username, 'p': password},
        ),
        context: ZfaContext.root(),
      ),
    );
    await admin.close();
    expect(login.errorOrNull, isNull, reason: '${login.errorOrNull}');
    final token = login.valueOrNull?.headers.entries
        .where((entry) => entry.key.toLowerCase() == 'vendure-auth-token')
        .map((entry) => entry.value)
        .firstOrNull;
    expect(
      token,
      isNotNull,
      reason: 'login returned no vendure-auth-token header',
    );

    final shop = HttpGraphqlTransport(
      endpoint: Uri.parse(endpoint),
      defaultHeaders: <String, String>{'authorization': 'Bearer $token'},
    );
    final result = await retryOnFlake(
      () => shop.send(
        const GraphqlRequest(document: '{ activeCustomer { id } }'),
        context: ZfaContext.root(),
      ),
    );
    await shop.close();

    expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
  }, skip: skip);

  // Issue #20: the superadmin API key is shop-scoped - it authorizes the Shop
  // API but the Admin API answers FORBIDDEN. The test is skipped (see below)
  // until the key's role carries admin-API authorization; the admin
  // login-session test covers the admin leg meanwhile.
  test(
    'the admin API authorizes the superadmin API key',
    () async {
      final admin = adminApiKeyTransport(Uri.parse(endpoint!), apiKey!);

      final result = await retryOnFlake(
        () => admin.send(
          const GraphqlRequest(document: '{ channels { totalItems } }'),
          context: ZfaContext.root(),
        ),
      );
      await admin.close();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      final channels = result.valueOrNull?.data?['channels'];
      expect(
        (channels as Map<String, Object?>?)?['totalItems'],
        isA<int>(),
        reason:
            'the admin API refused the API key (issue #20): '
            '${result.valueOrNull?.errors}',
      );
    },
    skip:
        'the API key is shop-scoped on the admin API (issue #20); '
        'the login-session test covers the admin leg',
  );

  test('an admin login token reaches the admin API', () async {
    final username = Platform.environment['VENDURE_ADMIN_USERNAME'];
    final password = Platform.environment['VENDURE_ADMIN_PASSWORD'];
    if (username == null || password == null) {
      markTestSkipped(
        'set VENDURE_ADMIN_USERNAME and VENDURE_ADMIN_PASSWORD to run the admin login check',
      );
      return;
    }

    final adminEndpoint = Uri.parse(endpoint!).replace(path: '/admin-api');
    final loginTransport = HttpGraphqlTransport(endpoint: adminEndpoint);
    final login = await retryOnFlake(
      () => loginTransport.send(
        GraphqlRequest(
          document: r'mutation($u: String!, $p: String!) { login(username: $u, password: $p) { __typename ... on ErrorResult { errorCode } } }',
          variables: <String, Object?>{'u': username, 'p': password},
        ),
        context: ZfaContext.root(),
      ),
    );
    await loginTransport.close();
    final token = login.valueOrNull?.headers.entries
        .where((entry) => entry.key.toLowerCase() == 'vendure-auth-token')
        .map((entry) => entry.value)
        .firstOrNull;
    expect(
      token,
      isNotNull,
      reason:
          'login returned no vendure-auth-token header: '
          '${login.valueOrNull?.data?['login']}',
    );

    final sessionTransport = HttpGraphqlTransport(
      endpoint: adminEndpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer $token'},
    );
    final channels = await retryOnFlake(
      () => sessionTransport.send(
        const GraphqlRequest(document: '{ channels { totalItems } }'),
        context: ZfaContext.root(),
      ),
    );
    await sessionTransport.close();

    expect(channels.errorOrNull, isNull, reason: '${channels.errorOrNull}');
    expect(
      channels.valueOrNull?.data?['channels'],
      isA<Map<String, Object?>>(),
    );
  }, skip: skip);
}
