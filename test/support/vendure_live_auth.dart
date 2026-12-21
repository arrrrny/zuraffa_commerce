import 'package:zuraffa_commerce/commerce.dart';

/// The Admin API transport the live Vendure checks use with the API key.
///
/// Vendure's standard APIKeyStrategy reads `Authorization: Bearer <key>`.
HttpGraphqlTransport adminApiKeyTransport(Uri shopEndpoint, String apiKey) =>
    HttpGraphqlTransport(
      endpoint: shopEndpoint.replace(path: '/admin-api'),
      defaultHeaders: <String, String>{'authorization': 'Bearer $apiKey'},
    );
