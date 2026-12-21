import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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
      const CheckoutGuard(GuardSession(authenticated: true))
          .canActivate(state, context),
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

  test('a redirect cycle terminates in the documented fallback', () async {
    final resolution = await followGuards(
      '/checkout',
      guardsFor: (location) => switch (location) {
        '/checkout' => const <ZfaRouteGuard>[_LoopGuard('/login')],
        '/login' => const <ZfaRouteGuard>[_LoopGuard('/checkout')],
        _ => const <ZfaRouteGuard>[],
      },
      context: context,
      fallback: '/',
    );

    expect(resolution.cycleTerminated, isTrue);
    expect(resolution.location, '/');
    expect(resolution.visited, <String>['/checkout', '/login', '/']);
  });

  test('a guard that always redirects fresh locations is capped', () async {
    var step = 0;
    final resolution = await followGuards(
      '/checkout',
      guardsFor: (_) => <ZfaRouteGuard>[
        _FreshLoopGuard(() => '/step-${step++}'),
      ],
      context: context,
      fallback: '/',
      maxRedirects: 4,
    );

    expect(resolution.cycleTerminated, isTrue);
    expect(resolution.location, '/');
    expect(resolution.visited, hasLength(6));
  });

  test('a checkout redirect returns to the checkout afterwards', () async {
    final redirected = await followGuards(
      '/checkout',
      guardsFor: (location) => location == '/checkout'
          ? const <ZfaRouteGuard>[CheckoutGuard(GuardSession())]
          : const <ZfaRouteGuard>[],
      context: context,
    );

    expect(redirected.location, '/login');
    expect(redirected.returnTo, '/checkout');

    final resumed = await followGuards(
      redirected.returnTo!,
      guardsFor: (location) => location == '/checkout'
          ? const <ZfaRouteGuard>[
              CheckoutGuard(GuardSession(authenticated: true)),
            ]
          : const <ZfaRouteGuard>[],
      context: context,
    );
    expect(resumed.location, '/checkout');
    expect(resumed.returnTo, isNull);
  });

  test('a non-admin refusal ends the chain without a redirect', () async {
    final resolution = await followGuards(
      '/admin/orders',
      guardsFor: (location) => location.startsWith('/admin')
          ? const <ZfaRouteGuard>[AdminGuard(GuardSession())]
          : const <ZfaRouteGuard>[],
      context: context,
    );

    expect(resolution.refused, isTrue);
    expect(resolution.location, '/admin/orders');
    expect(resolution.cycleTerminated, isFalse);
  });
}

/// Rejects everything and redirects to a fixed location.
final class _LoopGuard extends ZfaRouteGuard {
  const _LoopGuard(this.target);

  final String target;

  @override
  bool canActivate(ZfaRouteState state, ZfaContext context) => false;

  @override
  String? onRejected(ZfaRouteState state, ZfaContext context) => target;
}

/// Rejects everything and redirects to a fresh location every time.
final class _FreshLoopGuard extends ZfaRouteGuard {
  const _FreshLoopGuard(this.next);

  final String Function() next;

  @override
  bool canActivate(ZfaRouteState state, ZfaContext context) => false;

  @override
  String? onRejected(ZfaRouteState state, ZfaContext context) => next();
}
