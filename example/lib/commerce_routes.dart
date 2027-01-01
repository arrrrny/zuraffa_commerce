import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'src/application/routing/guards.dart';

/// One tab of the commerce tab shell: the router route name, the location,
/// the chrome label and the icon the `NavigationBar` shows.
///
/// The seven tabs mirror the app's shell (`Home`, `Search`, `Cart`, `Dashboard`,
/// `Account`, `Tools`, `Studio`) and are the `ZfaTabDestination` entries of the
/// router's tab shell (issue #130, ZC-009).
class CommerceTab {
  const CommerceTab({
    required this.id,
    required this.path,
    required this.label,
    required this.icon,
  });

  /// The route name the router switches tabs by.
  final String id;

  /// The location, e.g. `/cart`.
  final String path;

  /// The `NavigationBar` label and `AppBar` title.
  final String label;

  /// The `NavigationBar` icon.
  final IconData icon;
}

/// The seven tabs of the commerce shell, in order.
const List<CommerceTab> commerceTabs = <CommerceTab>[
  CommerceTab(id: 'home', path: '/home', label: 'Home', icon: Icons.storefront),
  CommerceTab(
    id: 'search',
    path: '/search',
    label: 'Search',
    icon: Icons.search,
  ),
  CommerceTab(
    id: 'cart',
    path: '/cart',
    label: 'Cart',
    icon: Icons.shopping_cart,
  ),
  CommerceTab(
    id: 'dashboard',
    path: '/dashboard',
    label: 'Dashboard',
    icon: Icons.dashboard,
  ),
  CommerceTab(
    id: 'account',
    path: '/account',
    label: 'Account',
    icon: Icons.person,
  ),
  CommerceTab(id: 'tools', path: '/tools', label: 'Tools', icon: Icons.build),
  CommerceTab(id: 'studio', path: '/studio', label: 'Studio', icon: Icons.code),
];

/// Typed `@ZfaRoute` entries (issue #130): one per routed destination, with
/// the guard TYPES in [ZfaRoute.middleware] for the guarded families.
///
/// The five main tabs (`/home`, `/search`, `/cart`, `/dashboard`, `/account`)
/// are the shell's tabs; the remaining entries are pushable routes. The
/// notification center is the shell chrome's existing notifications action
/// target under the router (the monolith pushed it with a full-screen route).
const ZfaRoute _homeRoute = ZfaRoute(path: '/home', name: 'home');
const ZfaRoute _searchRoute = ZfaRoute(path: '/search', name: 'search');
const ZfaRoute _productRoute = ZfaRoute(
  path: '/product/:slug',
  name: 'productDetail',
);
const ZfaRoute _cartRoute = ZfaRoute(path: '/cart', name: 'cart');
const ZfaRoute _checkoutRoute = ZfaRoute(
  path: '/checkout',
  name: 'checkout',
  middleware: <Type>[CheckoutGuard],
);
const ZfaRoute _dashboardRoute = ZfaRoute(
  path: '/dashboard',
  name: 'dashboard',
);
const ZfaRoute _adminStudioRoute = ZfaRoute(
  path: '/admin/studio',
  name: 'adminStudio',
  middleware: <Type>[AdminGuard],
);
const ZfaRoute _adminImporterRoute = ZfaRoute(
  path: '/admin/importer',
  name: 'adminImporter',
  middleware: <Type>[AdminGuard],
);
const ZfaRoute _adminPromosRoute = ZfaRoute(
  path: '/admin/promos',
  name: 'adminPromos',
  middleware: <Type>[AdminGuard],
);
const ZfaRoute _accountRoute = ZfaRoute(path: '/account', name: 'account');
const ZfaRoute _supportRoute = ZfaRoute(path: '/support', name: 'support');
const ZfaRoute _assistantRoute = ZfaRoute(
  path: '/assistant',
  name: 'assistant',
);
const ZfaRoute _scannerRoute = ZfaRoute(path: '/scanner', name: 'scanner');
const ZfaRoute _notificationsRoute = ZfaRoute(
  path: '/notifications',
  name: 'notifications',
);
// Supporting routes for the app's existing notifications flow, which must
// stay on the single router path (the shell's notifications action and the
// notification target the center opens). Not part of the issue's 13 primary
// routes; they preserve pre-existing behavior under the router.
const ZfaRoute _notificationTargetRoute = ZfaRoute(
  path: '/notification/target',
  name: 'notificationTarget',
);

/// Every typed route entry, in table order (the 13 issue routes + the shell
/// + the notification-center action target).
const List<ZfaRoute> commerceRouteEntries = <ZfaRoute>[
  _homeRoute,
  _searchRoute,
  _productRoute,
  _cartRoute,
  _checkoutRoute,
  _dashboardRoute,
  _adminStudioRoute,
  _adminImporterRoute,
  _adminPromosRoute,
  _accountRoute,
  _supportRoute,
  _assistantRoute,
  _scannerRoute,
  _notificationsRoute,
  _notificationTargetRoute,
];

/// Builds the guarded redirect for one location: follows the guards that
/// apply to it ([CheckoutGuard] on `/checkout`, [AdminGuard] on `/admin/*`)
/// through [followGuards] and answers the location to navigate to —
/// `null` when the location is accepted (stay), the redirect target when a
/// guard redirects, and [fallback] when a guard refuses without one (a typed
/// refusal must not leave the forbidden route visible).
Future<String?> _guardedRedirect(
  ZfaRouteState state,
  ZfaContext context,
  GuardSession Function() session, {
  String fallback = '/',
}) async {
  final resolution = await followGuards(
    state.location,
    guardsFor: (String location) => switch (location) {
      '/checkout' => <ZfaRouteGuard>[
        CheckoutGuard(session(), loginLocation: '/account'),
      ],
      _ when location.startsWith('/admin') => <ZfaRouteGuard>[
        AdminGuard(session()),
      ],
      _ => const <ZfaRouteGuard>[],
    },
    context: context,
    fallback: fallback,
  );
  if (resolution.refused) return fallback;
  if (resolution.location == state.location) return null;
  return resolution.location;
}

/// Builds the router destination table: a five-tab shell at `/` plus the
/// pushable routes.
///
/// [tabContent] renders a tab's body (the app's tab content, supplied by the
/// shell) and [routeBuilder] renders a push route's body (also supplied by
/// the shell, which owns the screens). [session] backs the guards. The shell
/// may pass [tabShellBuilder] to wrap the `ZfaTabShellNavigator` in the app
/// chrome (the router's shell chrome).
List<ZfaDestination> commerceDestinations({
  required Widget Function(BuildContext context, String tabId) tabContent,
  required Widget Function(BuildContext context, ZfaRouteState state)
  routeBuilder,
  required GuardSession Function() session,
  Widget Function(ZfaTabShellNavigator navigator)? tabShellBuilder,
}) {
  Widget plain(ZfaRouteState state) =>
      Builder(builder: (context) => routeBuilder(context, state));
  Widget tabBody(String tabId) =>
      Builder(builder: (context) => tabContent(context, tabId));

  return <ZfaDestination>[
    ZfaDestination(
      name: 'shell',
      path: '/',
      tabs: <ZfaTabDestination>[
        for (final CommerceTab tab in commerceTabs)
          ZfaTabDestination(
            name: tab.id,
            path: tab.path,
            builder: (ZfaRouteState state) => tabBody(tab.id),
          ),
      ],
      tabShellBuilder: tabShellBuilder,
    ),
    ZfaDestination(
      name: _productRoute.name!,
      path: _productRoute.path,
      builder: plain,
    ),
    ZfaDestination(
      name: _checkoutRoute.name!,
      path: _checkoutRoute.path,
      builder: plain,
      redirect: (ZfaRouteState state, ZfaContext context) =>
          _guardedRedirect(state, context, session),
    ),
    ZfaDestination(
      name: _adminStudioRoute.name!,
      path: _adminStudioRoute.path,
      builder: plain,
      redirect: (ZfaRouteState state, ZfaContext context) =>
          _guardedRedirect(state, context, session),
    ),
    ZfaDestination(
      name: _adminImporterRoute.name!,
      path: _adminImporterRoute.path,
      builder: plain,
      redirect: (ZfaRouteState state, ZfaContext context) =>
          _guardedRedirect(state, context, session),
    ),
    ZfaDestination(
      name: _adminPromosRoute.name!,
      path: _adminPromosRoute.path,
      builder: plain,
      redirect: (ZfaRouteState state, ZfaContext context) =>
          _guardedRedirect(state, context, session),
    ),
    ZfaDestination(
      name: _supportRoute.name!,
      path: _supportRoute.path,
      builder: plain,
    ),
    ZfaDestination(
      name: _assistantRoute.name!,
      path: _assistantRoute.path,
      builder: plain,
    ),
    ZfaDestination(
      name: _scannerRoute.name!,
      path: _scannerRoute.path,
      builder: plain,
    ),
    ZfaDestination(
      name: _notificationsRoute.name!,
      path: _notificationsRoute.path,
      builder: plain,
    ),
    ZfaDestination(
      name: _notificationTargetRoute.name!,
      path: _notificationTargetRoute.path,
      builder: plain,
    ),
  ];
}
