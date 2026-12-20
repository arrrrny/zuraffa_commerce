import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

/// Owns the signed-in [CustomerSession]: persists it, restores it on start,
/// and keeps the active tenant in step with the session.
final class ShopperSessionService {
  ShopperSessionService({
    required this.sessions,
    required this.tenants,
    this.sessionKey = 'active',
  });

  final ZfaStoreAdapter<CustomerSession> sessions;
  final TenantStore tenants;
  final String sessionKey;

  CustomerSession? _current;

  /// The session signed in during this process, if any.
  Result<CustomerSession?, AppFailure> current(ZfaContext context) =>
      Ok(_current);

  /// Reads the stored session and makes it current.
  ///
  /// An absent session is `Ok(null)`; a store failure is returned typed.
  Future<Result<CustomerSession?, AppFailure>> restore(
    ZfaContext context,
  ) async {
    final Result<CustomerSession?, AppFailure> read;
    try {
      read = await sessions.read(sessionKey);
    } on AppFailure catch (failure) {
      return Err(failure);
    }
    switch (read) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value == null) {
          return const Ok<CustomerSession?, AppFailure>(null);
        }
        _current = value;
        tenants.activate(value.activeTenantId);
        return Ok<CustomerSession?, AppFailure>(value);
    }
  }

  /// Signs [customerId] in and persists the session.
  Future<Result<CustomerSession, AppFailure>> signIn({
    required String customerId,
    required String restoreToken,
    String tenantId = 'shopper',
    DateTime? at,
    required ZfaContext context,
  }) async {
    final session = CustomerSession.fromTrusted(
      customerSessionId: sessionKey,
      customerId: customerId,
      activeTenantId: tenantId,
      restoreToken: restoreToken,
      signedInAt: at ?? DateTime.now().toUtc(),
    );
    final written = await sessions.upsert(session);
    switch (written) {
      case Err(:final failure):
        return Err(failure);
      case Ok():
    }
    _current = session;
    tenants.activate(tenantId);
    return Ok(session);
  }

  /// Clears the active session; tenant data is untouched.
  ///
  /// The persisted session (including its restore token) is deleted first, so
  /// a later [restore] cannot sign the customer back in. A store failure is
  /// returned typed and leaves the session in place.
  Future<Result<void, AppFailure>> signOut(ZfaContext context) async {
    final removed = await sessions.delete(sessionKey);
    switch (removed) {
      case Err(:final failure):
        return Err(failure);
      case Ok():
    }
    _current = null;
    tenants.activate(tenants.guestTenantId);
    return const Ok<void, AppFailure>(null);
  }
}
