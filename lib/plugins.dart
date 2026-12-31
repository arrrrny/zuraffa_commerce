// Plugin domain barrel.
//
// Conflict resolution (FR-008 / U8): when two plugin packages declare the same
// symbol name, the package exported FIRST in this file owns it and later
// packages hide it. The hidden declaration stays reachable by importing that
// package directly. Pinned by `test/export_conflicts_test.dart`.
//
// - EntityQuery:    canonical zuraffa_core declaration; notifications and
//                   permissions both re-export it (dev.70 train)
// - Freshness:      zuraffa_observability wins; zuraffa_storage hides it
// - EntitlementPatch: zuraffa_purchase wins; zuraffa_subscriptions hides it
// - PortableSession:  zuraffa_session wins; zuraffa_webview hides it
// - AuthCredentials:  zuraffa_auth wins; zuraffa_webview hides it
// - Redirect (+ companions): zuraffa_webview wins; zuraffa_minio hides it
// - MinioClient:    zuraffa_minio wins; zuraffa_storage hides it
library;

export 'package:zuraffa_auth/zuraffa_auth.dart';
export 'package:zuraffa_dashboard/zuraffa_dashboard.dart';
export 'package:zuraffa_file_picker/zuraffa_file_picker.dart';
export 'package:zuraffa_intents/zuraffa_intents.dart';
export 'package:zuraffa_messaging/zuraffa_messaging.dart';
export 'package:zuraffa_webview/zuraffa_webview.dart'
    hide AuthCredentials, PortableSession;
export 'package:zuraffa_minio/zuraffa_minio.dart'
    hide
        $Redirect,
        Redirect,
        RedirectCopyWith,
        RedirectFields,
        RedirectLenses,
        RedirectMockData,
        MinioClient;
export 'package:zuraffa_notifications/zuraffa_notifications.dart';
export 'package:zuraffa_observability/zuraffa_observability.dart';
export 'package:zuraffa_permissions/zuraffa_permissions.dart';
export 'package:zuraffa_purchase/zuraffa_purchase.dart';
export 'package:zuraffa_session/zuraffa_session.dart';
export 'package:zuraffa_storage/zuraffa_storage.dart'
    hide Freshness, MinioClient;
export 'package:zuraffa_subscriptions/zuraffa_subscriptions.dart'
    hide EntitlementPatch;
