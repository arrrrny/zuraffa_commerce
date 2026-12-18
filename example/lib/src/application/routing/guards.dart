import 'package:zuraffa_commerce/commerce.dart';

/// Session facts the guards read (a stand-in for the generated auth state).
final class GuardSession {
  const GuardSession({this.authenticated = false, this.admin = false});

  final bool authenticated;
  final bool admin;
}

/// Requires an authenticated shopper for `/checkout`.
final class CheckoutGuard extends ZfaRouteGuard {
  const CheckoutGuard(this.session, {this.loginLocation = '/login'});

  final GuardSession session;
  final String loginLocation;

  @override
  bool canActivate(ZfaRouteState state, ZfaContext context) =>
      session.authenticated;

  @override
  String? onRejected(ZfaRouteState state, ZfaContext context) => loginLocation;
}

/// Requires the admin role for `/admin/*`.
///
/// A non-admin is refused WITHOUT a redirect (`null`): the caller shows the
/// typed refusal instead of bouncing somewhere else.
final class AdminGuard extends ZfaRouteGuard {
  const AdminGuard(this.session);

  final GuardSession session;

  @override
  bool canActivate(ZfaRouteState state, ZfaContext context) => session.admin;

  @override
  String? onRejected(ZfaRouteState state, ZfaContext context) => null;
}
