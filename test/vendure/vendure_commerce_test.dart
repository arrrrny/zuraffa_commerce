import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../support/fake_vendure_server.dart';

void main() {
  test('the commerce facade lists products from the Shop API', () async {
    final server = await FakeVendureServer.start(
      replies: <VendureReply>[
        const VendureReply(
          body:
              '{"data":{"products":{"totalItems":1,"items":[{'
              '"id":"1","name":"Trail Runner","slug":"trail-runner",'
              '"enabled":true,"assets":[],"collections":[],'
              '"createdAt":"2026-12-18T00:00:00.000Z","description":"a shoe",'
              '"facetValues":[],"languageCode":"en","optionGroups":[],'
              '"translations":[],"updatedAt":"2026-12-18T00:00:00.000Z",'
              '"variantList":{"totalItems":0,"items":[]},"variants":[]'
              '}]}}}',
        ),
      ],
    );
    final transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    final commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );

    final listed = await commerce.catalog.products();

    expect(server.requests.single.path, '/shop-api');
    expect(server.requests.single.document, contains('products'));
    expect(listed.valueOrNull, isNotNull, reason: '${listed.errorOrNull}');
    await transport.close();
    await server.close();
  });

  test('activeOrder answers empty when the customer has no order', () async {
    final server = await FakeVendureServer.start(
      replies: <VendureReply>[
        const VendureReply(body: '{"data":{"activeOrder":null}}'),
      ],
    );
    final transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    final commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );

    final active = await commerce.order.activeOrder();

    expect(active.errorOrNull, isNull, reason: '${active.errorOrNull}');
    expect(active.valueOrNull, isNull);
    expect(server.requests.single.document, contains('activeOrder'));
    await transport.close();
    await server.close();
  });

  test('activeCustomer answers empty for a guest session', () async {
    final server = await FakeVendureServer.start(
      replies: <VendureReply>[
        const VendureReply(body: '{"data":{"activeCustomer":null}}'),
      ],
    );
    final transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    final commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );

    final active = await commerce.customer.activeCustomer();

    expect(active.errorOrNull, isNull, reason: '${active.errorOrNull}');
    expect(active.valueOrNull, isNull);
    expect(server.requests.single.document, contains('activeCustomer'));
    await transport.close();
    await server.close();
  });

  test('activeCustomer decodes a signed-in customer', () async {
    final server = await FakeVendureServer.start(
      replies: <VendureReply>[
        const VendureReply(
          body:
              '{"data":{"activeCustomer":{'
              '"id":"c1","firstName":"Ada","lastName":"Lovelace",'
              '"emailAddress":"ada@example.com","phoneNumber":null,'
              '"title":null,"customFields":null,'
              '"createdAt":"2026-12-18T00:00:00.000Z",'
              '"updatedAt":"2026-12-18T00:00:00.000Z",'
              '"addresses":[],"orders":{"items":[],"totalItems":0},'
              '"user":null}}}',
        ),
      ],
    );
    final transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    final commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );

    final active = await commerce.customer.activeCustomer();

    expect(active.errorOrNull, isNull, reason: '${active.errorOrNull}');
    expect(active.valueOrNull?.emailAddress, 'ada@example.com');
    await transport.close();
    await server.close();
  });

  test('activeCustomer decodes a nested address and country', () async {
    final server = await FakeVendureServer.start(
      replies: <VendureReply>[
        const VendureReply(
          body:
              '{"data":{"activeCustomer":{'
              '"id":"c1","firstName":"Ada","lastName":"Lovelace",'
              '"emailAddress":"ada@example.com","phoneNumber":null,'
              '"title":null,"customFields":null,'
              '"createdAt":"2026-12-18T00:00:00.000Z",'
              '"updatedAt":"2026-12-18T00:00:00.000Z",'
              '"addresses":[{'
              '"id":"a1","city":"Berlin","company":null,'
              '"country":{"id":"de","code":"DE","name":"Germany",'
              '"enabled":true,"languageCode":"de",'
              '"createdAt":"2026-12-18T00:00:00.000Z","customFields":null,'
              '"parent":null,"translations":[],"type":"country",'
              '"updatedAt":"2026-12-18T00:00:00.000Z"},'
              '"createdAt":"2026-12-18T00:00:00.000Z","customFields":null,'
              '"defaultBillingAddress":true,"defaultShippingAddress":false,'
              '"fullName":"Ada Lovelace","phoneNumber":null,'
              '"postalCode":"10115","province":"Berlin","streetLine1":"Main 1",'
              '"streetLine2":null,"updatedAt":"2026-12-18T00:00:00.000Z"'
              '}],'
              '"orders":{"items":[],"totalItems":0},"user":null}}}',
        ),
      ],
    );
    final transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    final commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );

    final active = await commerce.customer.activeCustomer();

    expect(active.errorOrNull, isNull, reason: '${active.errorOrNull}');
    expect(active.valueOrNull?.addresses?.single.country.code, 'DE');
    await transport.close();
    await server.close();
  });

  test(
    'a GraphQL error envelope through the facade is a typed failure',
    () async {
      final server = await FakeVendureServer.start(
        replies: <VendureReply>[
          const VendureReply(body: '{"errors":[{"message":"denied"}]}'),
        ],
      );
      final transport = HttpGraphqlTransport(
        endpoint: server.endpoint,
        defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
      );
      final commerce = VendureCommerce.create(
        port: GraphqlClient(transport: transport),
      );

      final listed = await commerce.catalog.products();

      expect(listed.errorOrNull, isA<AppFailure>());
      expect(listed.errorOrNull!.message, contains('denied'));
      await transport.close();
      await server.close();
    },
  );

  test('activeChannel decodes the channel', () async {
    final server = await FakeVendureServer.start(
      replies: <VendureReply>[
        const VendureReply(
          body:
              '{"data":{"activeChannel":{'
              '"id":"ch1","code":"default","token":"tok",'
              '"createdAt":"2026-12-18T00:00:00.000Z",'
              '"updatedAt":"2026-12-18T00:00:00.000Z",'
              '"availableCurrencyCodes":["USD"],"availableLanguageCodes":["en"],'
              '"defaultCurrencyCode":"USD","defaultLanguageCode":"en",'
              '"outOfStockThreshold":0,"pricesIncludeTax":true,'
              '"trackInventory":true,"customFields":null,'
              '"defaultShippingZone":null,"defaultTaxZone":null,"seller":null'
              '}}}',
        ),
      ],
    );
    final transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    final commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );

    final channel = await commerce.system.activeChannel();

    expect(channel.errorOrNull, isNull, reason: '${channel.errorOrNull}');
    expect(channel.valueOrNull?.code, 'default');
    await transport.close();
    await server.close();
  });

  test('logoutAndClear answers through the auth facade', () async {
    final server = await FakeVendureServer.start(
      replies: <VendureReply>[
        const VendureReply(body: '{"data":{"logout":{"success":true}}}'),
      ],
    );
    final transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    final commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );

    final cleared = await commerce.auth.logoutAndClear(ZfaContext.root());

    expect(cleared.errorOrNull, isNull, reason: '${cleared.errorOrNull}');
    await transport.close();
    await server.close();
  });
}
