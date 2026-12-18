import 'package:zuraffa_core/zuraffa_core.dart';

import 'zuraffa_commerce_config.dart';

/// Derived accessors and boundary validation for [ZuraffaCommerceConfig].
///
/// The value itself is Zorphy-generated; these members are derived rules that
/// the generator does not own.
extension ZuraffaCommerceConfigX on ZuraffaCommerceConfig {
  /// `true` when no live endpoint is configured: the bundle wires the fake
  /// GraphQL transport and needs no network.
  bool get isMockFirst => vendureEndpoint == null;

  /// Validates the endpoint shape.
  ///
  /// Mock-first is always valid. A live endpoint must be an absolute
  /// `http`/`https` URI with a host.
  Result<void, AppFailure> validate() {
    final endpoint = vendureEndpoint;
    if (endpoint == null) {
      return const Ok<void, AppFailure>(null);
    }
    final validScheme = endpoint.scheme == 'http' || endpoint.scheme == 'https';
    if (!endpoint.isAbsolute || endpoint.host.isEmpty || !validScheme) {
      return Err<void, AppFailure>(
        AppFailure.boundaryViolation(
          message:
              'vendureEndpoint must be an absolute http(s) URI with a host',
          violations: <FieldViolation>[
            FieldViolation(
              path: 'vendureEndpoint',
              expected: 'absolute http(s) URI with a host',
              actual: endpoint.toString(),
            ),
          ],
        ),
      );
    }
    return const Ok<void, AppFailure>(null);
  }
}
