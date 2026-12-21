import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/identity/session_service.dart';
import '../../infrastructure/storage/tenant_store.dart';

/// Sign-in / sign-out surface over [ShopperSessionService].
///
/// The shell owns the session and the tenant store; this view only renders the
/// current identity and performs the one transition the button names.
class SignInView extends StatelessWidget {
  const SignInView({
    super.key,
    required this.session,
    required this.tenants,
    required this.onChanged,
  });

  final ShopperSessionService session;
  final TenantStore tenants;

  /// Called after a successful sign-in or sign-out so the shell can rebuild.
  final VoidCallback onChanged;

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ctx = ZfaContext.root();
    if (session.current(ctx).valueOrNull == null) {
      final signed = await session.signIn(
        customerId: 'cust-1',
        restoreToken: 'demo',
        context: ctx,
      );
      final failure = signed.errorOrNull;
      if (failure != null) {
        messenger.showSnackBar(SnackBar(content: Text(failure.message)));
        return;
      }
    } else {
      final signedOut = await session.signOut(ctx);
      final failure = signedOut.errorOrNull;
      if (failure != null) {
        messenger.showSnackBar(SnackBar(content: Text(failure.message)));
        return;
      }
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = session.current(ZfaContext.root()).valueOrNull;
    return ListTile(
      leading: Icon(signedIn == null ? Icons.person_off : Icons.person),
      title: Text(
        signedIn == null ? 'Guest' : 'Signed in as ${signedIn.customerId}',
      ),
      subtitle: Text('Tenant: ${tenants.activeTenantId}'),
      trailing: FilledButton(
        onPressed: () => _toggle(context),
        child: Text(signedIn == null ? 'Sign in' : 'Sign out'),
      ),
    );
  }
}
