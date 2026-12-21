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

/// The outcome of following guards from a requested location.
final class GuardResolution {
  const GuardResolution({
    required this.location,
    required this.visited,
    this.refused = false,
    this.cycleTerminated = false,
    this.returnTo,
  });

  /// The location the chain settled on (the requested one, a redirect
  /// target, or [followGuards]'s fallback).
  final String location;

  /// Every location the chain visited, in order.
  final List<String> visited;

  /// Whether a guard rejected the location without naming a redirect.
  final bool refused;

  /// Whether a redirect cycle (or the redirect cap) ended the chain at the
  /// documented fallback.
  final bool cycleTerminated;

  /// The originally requested location when the chain moved away from it,
  /// so a login flow can return there afterwards.
  final String? returnTo;
}

/// Follows the guards for each visited location from [requested] until one
/// accepts, refuses, or the chain cycles.
///
/// [guardsFor] resolves the guards guarding one location (the route table's
/// per-route guards), so the checkout guard never runs on the login page. The
/// first guard that rejects decides: its `onRejected` is the next location, or
/// `null` for a typed refusal. A redirect that revisits a location is a cycle
/// and terminates at [fallback]; the chain is also capped at [maxRedirects]
/// steps, so a guard that always redirects somewhere fresh still terminates.
Future<GuardResolution> followGuards(
  String requested, {
  required List<ZfaRouteGuard> Function(String location) guardsFor,
  required ZfaContext context,
  String fallback = '/',
  int maxRedirects = 8,
}) async {
  final visited = <String>[requested];
  var location = requested;
  for (var step = 0; step < maxRedirects; step++) {
    final uri = Uri.parse(location);
    final state = ZfaRouteState(
      location: location,
      path: uri.path,
      matchedLocation: uri.path,
      queryParameters: uri.queryParameters,
    );
    ZfaRouteGuard? rejecting;
    for (final guard in guardsFor(location)) {
      if (!await guard.canActivate(state, context)) {
        rejecting = guard;
        break;
      }
    }
    final String? returnTo = location == requested ? null : requested;
    if (rejecting == null) {
      return GuardResolution(
        location: location,
        visited: List<String>.unmodifiable(visited),
        returnTo: returnTo,
      );
    }
    final redirect = await rejecting.onRejected(state, context);
    if (redirect == null) {
      return GuardResolution(
        location: location,
        visited: List<String>.unmodifiable(visited),
        refused: true,
        returnTo: returnTo,
      );
    }
    if (visited.contains(redirect)) {
      return GuardResolution(
        location: fallback,
        visited: List<String>.unmodifiable(<String>[...visited, fallback]),
        cycleTerminated: true,
        returnTo: requested,
      );
    }
    location = redirect;
    visited.add(location);
  }
  return GuardResolution(
    location: fallback,
    visited: List<String>.unmodifiable(<String>[...visited, fallback]),
    cycleTerminated: true,
    returnTo: requested,
  );
}
