import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../application/checkout/monetization.dart';
import '../application/identity/profile_switch_service.dart';
import '../application/identity/session_service.dart';
import '../domain/domain.dart';
import '../infrastructure/notifications/notification_center.dart';
import '../infrastructure/permissions/permission_gateway.dart';
import '../presentation/permissions/always_granted_dialogs.dart';
import 'commerce_tab_shell_state.dart';

/// The seven-tab commerce shell: Home, Search, Cart, Dashboard, Account, Tools,
/// Studio.
///
/// The widget is the seam holder (market change, permission/session/profile/
/// notification/monetization seams); [CommerceTabShellState] (in
/// `commerce_tab_shell_state.dart`) owns the services, the [CartSession], the
/// router bundle and the tab and route bodies.
class CommerceTabShell extends StatefulWidget {
  const CommerceTabShell({
    super.key,
    this.bootstrap,
    this.onMarketChanged,
    this.permissionDialogs = const AlwaysGrantedDialogs(),
    this.session,
    this.profiles,
    this.notificationInbox,
    this.notificationCenter,
    this.monetization,
    this.versionGate,
    this.breaker,
  });

  /// The real composition root when the app boots it; null in the standalone
  /// shell (tests), which falls back to real in-memory storage.
  final ZuraffaBootstrap? bootstrap;

  /// Called from the Account tab when the shopper picks another market.
  final ValueChanged<ZfaMarketContext>? onMarketChanged;

  /// The OS permission dialog seam; granted by default until a platform
  /// adapter (zuraffa_permissions) is wired.
  final PermissionRequestPort permissionDialogs;

  /// The session service seam; the shell builds the app's when null.
  final ShopperSessionService? session;

  /// The profile switcher seam; the shell builds the app's when null.
  final ProfileSwitchService? profiles;

  /// The notification inbox seam; the shell builds the app's when null.
  final ZfaStoreAdapter<NotificationItem>? notificationInbox;

  /// The notification center seam; the shell builds the app's when null.
  final NotificationCenter? notificationCenter;

  /// The monetization seam; the shell builds the demo composition when null.
  /// Injecting a failing service exercises the redemption-failure snackbar.
  final MonetizationService? monetization;

  /// The version-gate seam; the shell builds its own when null. Tests pass a
  /// pre-configured gate to exercise every dashboard label arm.
  final AppVersionGateService? versionGate;

  /// The circuit-breaker seam; the shell builds its own when null. Tests pass
  /// a virtual-clock breaker to drive the open/half-open label arms.
  final CircuitBreakerMiddleware<Object?, Object?>? breaker;

  @override
  State<CommerceTabShell> createState() => CommerceTabShellState();
}
