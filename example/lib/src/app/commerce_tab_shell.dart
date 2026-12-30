import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/ui.dart';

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
/// The widget owns the shell chrome (tabs, shortcuts, Scaffold) via
/// [buildShell]; [CommerceTabShellState] (in `commerce_tab_shell_state.dart`)
/// owns the services, the [CartSession] and the tab bodies. The widget is the
/// seam holder (market change, permission/session/profile/notification/monetization seams).
class CommerceTabShell extends StatefulWidget {
  const CommerceTabShell({
    super.key,
    this.onMarketChanged,
    this.permissionDialogs = const AlwaysGrantedDialogs(),
    this.session,
    this.profiles,
    this.notificationInbox,
    this.notificationCenter,
    this.monetization,
  });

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

  /// The seven tabs, in tab order (Home, Search, Cart, Dashboard, Account, Tools, Studio).
  static const List<({String label, IconData icon})> tabs =
      <({String label, IconData icon})>[
        (label: 'Home', icon: Icons.storefront),
        (label: 'Search', icon: Icons.search),
        (label: 'Cart', icon: Icons.shopping_cart),
        (label: 'Dashboard', icon: Icons.dashboard),
        (label: 'Account', icon: Icons.person),
        (label: 'Tools', icon: Icons.build),
        (label: 'Studio', icon: Icons.code),
      ];

  /// The digit shortcuts for the seven tabs, in tab order.
  static const List<LogicalKeyboardKey> tabKeys = <LogicalKeyboardKey>[
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
  ];

  /// Builds the shell chrome (shortcuts, Scaffold, app bar, navigation bar)
  /// around [state]'s tab body and seams.
  static Widget buildShell(CommerceTabShellState state, BuildContext context) {
    assert(tabs.length == tabKeys.length, 'every tab has a digit shortcut');
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        for (var index = 0; index < tabs.length; index++)
          SingleActivator(tabKeys[index]):
              () => state.selectTabFromShortcut(index),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(state.tabLabels[state.index]),
            actions: state.appBarActions(context),
          ),
          body: state.body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: state.index,
            onDestinationSelected: state.selectTab,
            destinations: <Widget>[
              for (var index = 0; index < tabs.length; index++)
                NavigationDestination(
                  icon: Icon(tabs[index].icon),
                  label: state.tabLabels[index],
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  State<CommerceTabShell> createState() => CommerceTabShellState();
}
