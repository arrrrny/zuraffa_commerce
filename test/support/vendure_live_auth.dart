import 'package:zuraffa_commerce/commerce.dart';

/// The Admin API transport the live Vendure checks use with the API key.
///
/// Vendure reads the API key from its configured `apiKeyHeaderKey`
/// (`vendure-api-key` by default, the same header the SDK's
/// `VendureConfig.apiKeyHeaderKey` sends on the Shop API) on the Admin API as
/// well as the Shop API. It does NOT read an `Authorization: Bearer` header:
/// a key sent that way is ignored and the request runs unauthenticated, which
/// is why `{ channels { totalItems } }` answered FORBIDDEN (issue #63).
HttpGraphqlTransport adminApiKeyTransport(Uri shopEndpoint, String apiKey) =>
    HttpGraphqlTransport(
      endpoint: shopEndpoint.replace(path: '/admin-api'),
      defaultHeaders: <String, String>{'vendure-api-key': apiKey},
    );
