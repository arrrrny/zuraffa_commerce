import 'package:flutter_test/flutter_test.dart';

import 'support/package_graph.dart';

import 'package:zuraffa_commerce/plugins.dart';

void main() {
  test('plugins.dart exports the plugin package group', () {
    // One module/entry symbol per bundled plugin package. Each reference fails
    // to compile if that package drops out of the barrel.
    final surface = <Type>[
      AuthModule,
      SessionModule,
      PurchaseModule,
      SubscriptionsModule,
      StorageModule,
      Minio,
      PermissionsModule,
      NotificationsModule,
      MessagingModule,
      FilePickerModule,
      IntentsModule,
      Cookie,
      ObservabilityModule,
      DashboardModule,
    ];

    // The real assertion: every bundled package is resolved into the
    // graph. The type references above are a compile-time contract -
    // a missing export fails to compile rather than at runtime.
    expect(
      resolvedPackageNames(),
      containsAll(<String>[
        'zuraffa_auth',
        'zuraffa_dashboard',
        'zuraffa_intents',
        'zuraffa_messaging',
        'zuraffa_minio',
        'zuraffa_notifications',
        'zuraffa_observability',
        'zuraffa_permissions',
        'zuraffa_purchase',
        'zuraffa_session',
        'zuraffa_storage',
        'zuraffa_subscriptions',
        'zuraffa_webview',
      ]),
    );
    expect(surface, isNotEmpty);
  });
}
