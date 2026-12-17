import 'package:flutter_test/flutter_test.dart';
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

    expect(surface, hasLength(14));
  });
}
