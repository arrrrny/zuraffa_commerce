import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/commerce_routes.dart';
import 'package:zuraffa_commerce_example/src/application/routing/guards.dart';

/// Builds the commerce destination table with [session] backing the guards.
List<ZfaDestination> _destinations(GuardSession Function() session) =>
    commerceDestinations(
      tabContent: (context, tabId) => const SizedBox.shrink(),
      routeBuilder: (context, state) => const SizedBox.shrink(),
      session: session,
    );

ZfaDestination _byPath(List<ZfaDestination> destinations, String path) =>
    destinations.firstWhere((d) => d.path == path);

Future<ZfaRouteState> _state(String location) =>
    const ZfaRouteInformationParser().parseRouteInformation(
      RouteInformation(uri: Uri.parse(location)),
    );

void main() {
  final context = ZfaContext.root();

  test('/checkout unauthenticated redirects to the account location', () async {
    final dest = _byPath(
      _destinations(() => const GuardSession()),
      '/checkout',
    );
    expect(
      await dest.redirect!(await _state('/checkout'), context),
      '/account',
    );
  });

  test('/checkout authenticated stays put', () async {
    final dest = _byPath(
      _destinations(() => const GuardSession(authenticated: true)),
      '/checkout',
    );
    expect(await dest.redirect!(await _state('/checkout'), context), isNull);
  });

  test('/admin/studio non-admin is refused to the fallback', () async {
    final dest = _byPath(
      _destinations(() => const GuardSession(authenticated: true)),
      '/admin/studio',
    );
    expect(await dest.redirect!(await _state('/admin/studio'), context), '/');
  });

  test('/admin/studio admin stays put', () async {
    final dest = _byPath(
      _destinations(() => const GuardSession(admin: true)),
      '/admin/studio',
    );
    expect(
      await dest.redirect!(await _state('/admin/studio'), context),
      isNull,
    );
  });

  test(
    '/admin/importer non-admin falls back and /admin/promos admin stays put',
    () async {
      final nonAdmin = _byPath(
        _destinations(() => const GuardSession(authenticated: true)),
        '/admin/importer',
      );
      expect(
        await nonAdmin.redirect!(await _state('/admin/importer'), context),
        '/',
      );
      final admin = _byPath(
        _destinations(() => const GuardSession(admin: true)),
        '/admin/promos',
      );
      expect(
        await admin.redirect!(await _state('/admin/promos'), context),
        isNull,
      );
    },
  );
}
