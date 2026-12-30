import '../../infrastructure/permissions/permission_gateway.dart';

/// Demo permission dialogs: every capability is granted until a platform
/// adapter (zuraffa_permissions) is wired.
class AlwaysGrantedDialogs implements PermissionRequestPort {
  const AlwaysGrantedDialogs();

  @override
  Future<String> request(String capability) async => 'granted';
}
