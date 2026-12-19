import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/failures.dart';
import 'package:zuraffa_commerce_example/src/application/identity/profile_switch_service.dart';

/// The OS permission dialog seam: answers the outcome as a string
/// (`granted` | `denied` | `blocked`).
abstract interface class PermissionRequestPort {
  Future<String> request(String capability);
}

/// Turns OS permission outcomes and profile roles into typed results.
final class PermissionGateway {
  PermissionGateway({required this.dialogs, required this.profiles});

  final PermissionRequestPort dialogs;
  final ProfileSwitchService profiles;

  /// Asks for [capability]; a denial is a typed failure naming it.
  Future<Result<String, AppFailure>> ensure(String capability) async {
    final String outcome;
    try {
      outcome = await dialogs.request(capability);
    } on Object catch (error) {
      return Err(
        AppFailure.unexpected(message: 'permission request failed: $error'),
      );
    }
    switch (outcome) {
      case 'granted':
        return const Ok<String, AppFailure>('granted');
      case 'denied':
        return Err(permissionDenied(capability));
      case 'blocked':
        return Err(
          permissionDenied(capability, detail: 'blocked in the OS settings'),
        );
      default:
        return Err(
          permissionDenied(capability, detail: 'unknown outcome: $outcome'),
        );
    }
  }

  /// Succeeds only under the store-admin profile.
  ///
  /// An active tenant with no registered profile is a typed failure, never a
  /// bare `StateError` from a force-unwrap. [context] is the caller's: its
  /// trace id, deadline and cancellation reach the profile lookup.
  Result<void, AppFailure> authorizeAdmin(ZfaContext context) {
    final active = profiles.active(context).valueOrNull;
    if (active == null) {
      return Err(
        AppFailure.notFound(
          message:
              'no profile for active tenant: '
              '${profiles.tenants.activeTenantId}',
          code: 'profile_missing',
        ),
      );
    }
    return active.role == 'storeAdmin'
        ? const Ok<void, AppFailure>(null)
        : Err(unauthorized('storeAdmin'));
  }
}
