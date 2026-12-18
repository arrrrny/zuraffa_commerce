import 'dart:async';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

/// Switches the active profile tenant and publishes the change once.
final class ProfileSwitchService {
  ProfileSwitchService({
    required this.tenants,
    required List<ProfileTenant> profiles,
  }) : _profiles = {for (final profile in profiles) profile.tenantId: profile};

  final TenantStore tenants;
  final Map<String, ProfileTenant> _profiles;
  final StreamController<ProfileTenant> _changes =
      StreamController<ProfileTenant>.broadcast();

  Stream<ProfileTenant> get changes => _changes.stream;

  ProfileTenant get active => _profiles[tenants.activeTenantId]!;

  Result<ProfileTenant, AppFailure> switchTo(String tenantId) {
    final target = _profiles[tenantId];
    if (target == null) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'unknown tenant: $tenantId',
          violations: [
            FieldViolation(
              path: '/tenantId',
              expected: _profiles.keys.join(' | '),
              actual: tenantId,
            ),
          ],
        ),
      );
    }
    if (tenants.activeTenantId == tenantId) return Ok(target);
    tenants.activate(tenantId);
    _changes.add(target);
    return Ok(target);
  }
}
