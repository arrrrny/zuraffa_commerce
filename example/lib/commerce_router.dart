import 'dart:async';

import 'package:flutter/services.dart'
    show LogicalKeyboardKey, KeyEvent, KeyDownEvent, KeyRepeatEvent;
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'src/application/routing/guards.dart';
import 'commerce_routes.dart';

/// Bridges the router delegate to the shell chrome: the current tab and the
/// tab-switch / route-push actions the chrome needs. The delegate is assigned
/// right after construction (the destinations — and therefore the chrome —
/// are built with a forward reference to it).
class _ChromeController {
  _ChromeController({required this.context});

  final ZfaContext context;

  /// Persistent focus node for the chrome root. Tab switches return focus here
  /// so digit shortcuts keep working after the router focuses a tab's content.
  final FocusNode chromeFocus = FocusNode();

  ZfaRouterDelegate? delegate;

  int get currentTab => delegate?.currentTab ?? 0;

  void goTab(String tabId) {
    final delegate = this.delegate;
    if (delegate == null) return;
    unawaited(
      delegate.goNamed(
        tabId,
        pathParameters: const <String, String>{},
        queryParameters: const <String, String>{},
        context: context,
      ),
    );
  }

  void pushRoute(String routeName) {
    final delegate = this.delegate;
    if (delegate == null) return;
    unawaited(
      delegate.pushNamed(
        routeName,
        pathParameters: const <String, String>{},
        queryParameters: const <String, String>{},
        context: context,
      ),
    );
  }
}

/// The app chrome around the router's seven-tab shell: the `AppBar` (title
/// follows the current tab; the notifications/support actions push their
/// routes), the `NavigationBar` (switches tabs through the router), and the
/// digit shortcuts (1–7 select tabs, guarded while an editable field owns
/// the focus — the same rule the monolith shell applied).
class _ChromeShell extends StatelessWidget {
  const _ChromeShell({
    required this.navigator,
    required this.controller,
    required this.labels,
  });

  final ZfaTabShellNavigator navigator;
  final _ChromeController controller;
  final List<String> Function(BuildContext context) labels;

  static const List<LogicalKeyboardKey> _digitKeys = <LogicalKeyboardKey>[
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
  ];

  void _selectTab(int index) {
    controller.goTab(commerceTabs[index].id);
    // Return focus to the chrome so the next digit shortcut still works: the
    // router may focus the new tab's first focusable (e.g. the search field),
    // which would otherwise swallow digits as text.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.chromeFocus.context != null) {
        controller.chromeFocus.requestFocus();
      }
    });
  }

  /// Whether the primary focus sits inside a text field (digits are text there).
  bool _focusIsInTextInput() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return false;
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null ||
        ctx.widget is EditableText;
  }

  /// Root-level digit shortcuts (1–7 select tabs). A root `Focus.onKey` — rather
  /// than `CallbackShortcuts` — keeps working when a tab's content takes focus,
  /// so tab switching never gets stuck after the first digit. Digits typed into
  /// an editable field are left to the field (they are text there).
  KeyEventResult _onDigitKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final index = _digitKeys.indexOf(event.logicalKey);
    if (index < 0) return KeyEventResult.ignored;
    if (_focusIsInTextInput()) return KeyEventResult.ignored;
    _selectTab(index);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final index = controller.currentTab.clamp(0, commerceTabs.length - 1);
    final market = ZfaMarketScope.maybeOf(context);
    final tabLabels = labels(context);
    return Focus(
      focusNode: controller.chromeFocus,
      autofocus: true,
      onKeyEvent: _onDigitKey,
      child: Directionality(
        textDirection: market?.isRtl == true
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(
            title: Text(tabLabels[index]),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.notifications),
                tooltip: 'Notifications',
                onPressed: () => controller.pushRoute('notifications'),
              ),
              IconButton(
                icon: const Icon(Icons.support_agent),
                tooltip: 'Support',
                onPressed: () => controller.pushRoute('support'),
              ),
            ],
          ),
          body: navigator,
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: _selectTab,
            destinations: <Widget>[
              for (var tab = 0; tab < commerceTabs.length; tab++)
                NavigationDestination(
                  icon: Icon(commerceTabs[tab].icon),
                  label: tabLabels[tab],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The live router bundle: the delegate (which implements
/// [ZfaNavigationPort]), the parser, and the [ZfaAppRouter] config
/// `MaterialApp.router` consumes.
class CommerceRouterBundle {
  CommerceRouterBundle({
    required this.delegate,
    required this.appRouter,
    required this.context,
  });

  final ZfaRouterDelegate delegate;
  final ZfaAppRouter appRouter;
  final ZfaContext context;

  /// The navigation port the app scopes ([ZfaScope<ZfaNavigationPort>]).
  ZfaNavigationPort get port => delegate;

  /// Releases the route-information provider and the delegate.
  void dispose() {
    appRouter.dispose();
    delegate.dispose();
  }
}

/// Builds the commerce router over the route table: a `ZfaRouterDelegate`
/// (implements [ZfaNavigationPort]) with the seven-tab shell and the guarded
/// push routes, a `ZfaRouteInformationParser`, and the `ZfaAppRouter` bundle.
///
/// [tabContent] renders a tab body and [routeBuilder] a push-route body;
/// both are supplied by the shell, which owns the screens and the app state.
/// [session] backs the `/checkout` and `/admin/*` guards. The app boots on
/// [initialLocation] (the home tab) and every deep link — including
/// `zuraffacommerce://product/:slug`, which the parser folds into
/// `/product/:slug` — resolves through this one router path.
CommerceRouterBundle createCommerceRouter({
  required Widget Function(BuildContext context, String tabId) tabContent,
  required Widget Function(BuildContext context, ZfaRouteState state)
  routeBuilder,
  required GuardSession Function() session,
  required List<String> Function(BuildContext context) labels,
  required ZfaContext context,
  String initialLocation = '/home',
}) {
  final controller = _ChromeController(context: context);
  final destinations = commerceDestinations(
    tabContent: tabContent,
    routeBuilder: routeBuilder,
    session: session,
    tabShellBuilder: (ZfaTabShellNavigator navigator) => _ChromeShell(
      navigator: navigator,
      controller: controller,
      labels: labels,
    ),
  );
  final delegate = ZfaRouterDelegate(
    context: context,
    destinations: destinations,
    homePath: '/',
    initialLocation: initialLocation,
  );
  controller.delegate = delegate;
  final appRouter = ZfaAppRouter(
    routerDelegate: delegate,
    routeInformationParser: const ZfaRouteInformationParser(),
    navigationPort: delegate,
  );
  return CommerceRouterBundle(
    delegate: delegate,
    appRouter: appRouter,
    context: context,
  );
}
