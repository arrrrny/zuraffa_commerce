import '../support.dart';

/// The shopper journey, shared by both hosts (A1, A4).
final class ShopperJourney {
  List<JourneyStep> get steps => <JourneyStep>[
    JourneyStep(name: 'home mounts', route: '/home'),
    JourneyStep(name: 'cart opens', route: '/cart'),
    JourneyStep(name: 'account opens', route: '/account'),
  ];

  Future<void> run(JourneyHost host) async {
    await host.start();
    for (final step in steps) {
      validateStep(step);
      final route = step.route;
      if (route != null) {
        await host.go(route);
        await host.settle();
        expectRoute(host.read(), route);
      }
    }
    await host.dispose();
  }
}
