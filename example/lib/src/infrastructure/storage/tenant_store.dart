import 'package:zuraffa_commerce/commerce.dart';

/// One isolated `ZfaStore` namespace per profile tenant.
///
/// Isolation is by partition ([ZfaStore.forProfile]), never by filtering a
/// shared list, so one tenant's handle cannot read another's records at all.
final class TenantStore {
  TenantStore(this._root, {this.guestTenantId = 'shopper'})
    : _activeTenantId = guestTenantId;

  final ZfaStore _root;

  /// The tenant a guest (signed-out) session acts as.
  final String guestTenantId;

  String _activeTenantId;

  /// The tenant the app currently acts as.
  String get activeTenantId => _activeTenantId;

  /// Switches the active tenant.
  void activate(String tenantId) => _activeTenantId = tenantId;

  /// The isolated store for [tenantId] (cached per scope by the root).
  ZfaStore scopeFor(String tenantId) =>
      _root.forProfile(ZfaProfileScope.named(tenantId));

  /// The isolated store for the active tenant.
  ZfaStore get activeScope => scopeFor(_activeTenantId);

  /// The scope for [tenantId], or a typed failure when it is missing/blank.
  ///
  /// A tenant-scoped query never falls back to an unscoped store: the absence
  /// of a tenant is a refusal, not a global read (edge case: tenant leakage).
  Result<ZfaStore, AppFailure> requireScope(String? tenantId) {
    final id = tenantId?.trim() ?? '';
    if (id.isEmpty) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'a tenant scope is required',
          code: 'tenant.required',
          violations: const <FieldViolation>[],
        ),
      );
    }
    return Ok(scopeFor(id));
  }
}
