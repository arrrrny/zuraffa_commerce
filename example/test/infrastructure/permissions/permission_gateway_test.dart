import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/profile_switch_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/permissions/permission_gateway.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

final class _ScriptedDialogs implements PermissionRequestPort {
  _ScriptedDialogs(this.outcomes);

  final List<String> outcomes;
  int calls = 0;

  @override
  Future<String> request(String capability) async {
    final outcome = outcomes[calls++ % outcomes.length];
    if (outcome == 'throw') throw StateError('platform channel exploded');
    return outcome;
  }
}

void main() {
  ProfileTenant tenant(String id) => ProfileTenant.fromTrusted(
    tenantId: id,
    displayName: id,
    storeNamespace: id,
    role: id == 'admin' ? 'storeAdmin' : 'shopper',
  );

  ProfileSwitchService profilesOn() => ProfileSwitchService(
    tenants: TenantStore(ZfaStore(registry: ZfaTypeRegistry())),
    profiles: [tenant('shopper'), tenant('admin')],
  );

  group('permission gateway', () {
    test('U23 a granted outcome returns granted', () async {
      final gateway = PermissionGateway(
        dialogs: _ScriptedDialogs(['granted']),
        profiles: profilesOn(),
      );

      final result = await gateway.ensure('camera');

      expect(result.valueOrNull, 'granted');
    });

    test(
      'U24 a denied outcome returns permissionDenied naming camera',
      () async {
        final gateway = PermissionGateway(
          dialogs: _ScriptedDialogs(['denied']),
          profiles: profilesOn(),
        );

        final result = await gateway.ensure('camera');

        expect(result.errorOrNull?.message, contains('camera'));
        expect(result.errorOrNull?.code, 'permission_denied');
      },
    );

    test('U25 a blocked outcome returns permissionDenied with the blocked '
        'reason', () async {
      final gateway = PermissionGateway(
        dialogs: _ScriptedDialogs(['blocked']),
        profiles: profilesOn(),
      );

      final result = await gateway.ensure('photos');

      expect(result.errorOrNull?.message, contains('blocked'));
      expect(result.errorOrNull?.message, contains('photos'));
    });

    PermissionGateway gatewayFor(String outcome) => PermissionGateway(
      dialogs: _ScriptedDialogs([outcome]),
      profiles: profilesOn(),
    );

    // U26: the full outcome vocabulary plus a throwing platform channel
    // (sampled at the boundaries - no property runner in the profile).
    test('U26 granted is an Ok', () async {
      final result = await gatewayFor('granted').ensure('camera');
      expect(result.isOk, isTrue);
    });

    test('U26 denied is a typed Err', () async {
      final result = await gatewayFor('denied').ensure('camera');
      expect(result.errorOrNull?.code, 'permission_denied');
    });

    test('U26 blocked is a typed Err', () async {
      final result = await gatewayFor('blocked').ensure('camera');
      expect(result.errorOrNull?.code, 'permission_denied');
    });

    test('U26 a throwing channel is a typed Err', () async {
      final result = await gatewayFor('throw').ensure('camera');
      expect(result.errorOrNull, isA<AppFailure>());
    });

    test('U27b authorizeAdmin with an unknown active tenant is a typed '
        'failure', () {
      final profiles = profilesOn();
      profiles.tenants.activate('ghost');
      final gateway = PermissionGateway(
        dialogs: _ScriptedDialogs(['granted']),
        profiles: profiles,
      );

      final result = gateway.authorizeAdmin(ZfaContext.root());

      expect(result.errorOrNull?.code, 'profile_missing');
    });

    test('U27 authorizeAdmin under shopper returns unauthorized', () {
      final gateway = PermissionGateway(
        dialogs: _ScriptedDialogs(['granted']),
        profiles: profilesOn(),
      );

      final result = gateway.authorizeAdmin(ZfaContext.root());

      expect(result.errorOrNull?.code, 'unauthorized');
      expect(result.errorOrNull?.message, contains('storeAdmin'));
    });

    test('U44 an unknown outcome is a typed failure', () async {
      final gateway = PermissionGateway(
        dialogs: _ScriptedDialogs(['mystery']),
        profiles: profilesOn(),
      );

      final result = await gateway.ensure('camera');

      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.message, contains('unknown outcome'));
    });
  });
}
