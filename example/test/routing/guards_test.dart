import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/src/application/routing/guards.dart';

void main() {
  final context = ZfaContext.root();
  late ZfaRouteState state;

  setUpAll(() async {
    state = await const ZfaRouteInformationParser().parseRouteInformation(
      RouteInformation(uri: Uri.parse('/checkout')),
    );
  });

  test('an authenticated shopper passes the checkout guard', () {
    expect(
      const CheckoutGuard(
        GuardSession(authenticated: true),
      ).canActivate(state, context),
      isTrue,
    );
  });

  test('an unauthenticated shopper is redirected to login', () {
    const guard = CheckoutGuard(GuardSession());

    expect(guard.canActivate(state, context), isFalse);
    expect(guard.onRejected(state, context), '/login');
  });

  test('a non-admin is refused without a redirect', () {
    const guard = AdminGuard(GuardSession(authenticated: true));

    expect(guard.canActivate(state, context), isFalse);
    expect(guard.onRejected(state, context), isNull);
  });

  test('an admin passes the admin guard', () {
    expect(
      const AdminGuard(GuardSession(admin: true)).canActivate(state, context),
      isTrue,
    );
  });
}
