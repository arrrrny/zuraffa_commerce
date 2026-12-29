import 'package:flutter_test/flutter_test.dart';
import 'package:vendure/vendure.dart' as vendure;
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart' as root;
import 'package:zuraffa_minio/zuraffa_minio.dart' as minio;
import 'package:zuraffa_storage/zuraffa_storage.dart' as storage;
import 'package:zuraffa_webview/zuraffa_webview.dart' as webview;
import 'package:zuraffa_core/zuraffa_core.dart' as core;
import 'package:zuraffa_flutter/zuraffa_flutter.dart' as flutter;
import 'package:zuraffa_notifications/zuraffa_notifications.dart' as notif;

void main() {
  test('every conflicted symbol resolves to exactly one declaration', () {
    // If two plugin packages exported the same name, these references would be
    // ambiguous and this file would fail to compile.
    final resolved = <Type>[
      EntityQuery,
      Freshness,
      EntitlementPatch,
      PortableSession,
      AuthCredentials,
      Redirect,
      $Redirect,
      RedirectCopyWith,
      RedirectFields,
      RedirectLenses,
      RedirectMockData,
      MinioClient,
    ];

    expect(resolved, hasLength(12));
  });

  test('MinioClient is owned by zuraffa_minio', () {
    // zuraffa_storage also exports the MinioClient name; zuraffa_minio is
    // exported first in the plugins barrel, so its declaration wins.
    expect(MinioClient, minio.MinioClient);
    expect(MinioClient, isNot(storage.MinioClient));
  });

  test('the Redirect family is owned by zuraffa_webview', () {
    // zuraffa_minio's S3 models export a same-named Redirect family; the
    // webview declaration is the pre-existing API (a sealed InterceptionAction
    // subtype), so it must stay the one the plugins barrel exposes.
    expect(Redirect, webview.Redirect);
    expect(Redirect, isNot(minio.Redirect));
    expect($Redirect, webview.$Redirect);
    expect(RedirectCopyWith, webview.RedirectCopyWith);
    expect(RedirectFields, webview.RedirectFields);
    expect(RedirectLenses, webview.RedirectLenses);
    expect(RedirectMockData, webview.RedirectMockData);
  });

  test('the root barrel keeps vendure as the Tag family owner', () {
    // plugins.dart (zuraffa_minio) exports a same-named S3 Tag family;
    // vendure's pre-existing declaration wins in the umbrella.
    expect(root.Tag, vendure.Tag);
    expect(root.$Tag, vendure.$Tag);
    expect(root.TagCopyWith, vendure.TagCopyWith);
    expect(root.TagFields, vendure.TagFields);
    expect(root.TagLenses, vendure.TagLenses);
    expect(root.TagMockData, vendure.TagMockData);
  });

  // Issue #149: pin the single owner of every name that collides across the
  // fleet. core (via commerce.dart, exported first) owns the DI providers; the
  // root barrel hides the zuraffa copies. On the pinned dev.68 train the
  // EntityQuery single owner is the notifications plugin (core 68 has no runtime
  // EntityQuery export — the dev.69 runtime one is what the pubspec pin avoids).
  test('issue #149: the umbrella owns core DI names and the notifications EntityQuery', () {
    expect(
      root.ProcessIdempotencyOwnerProvider,
      core.ProcessIdempotencyOwnerProvider,
    );
    expect(
      root.ProcessIdempotencyOwnerProvider,
      isNot(flutter.ProcessIdempotencyOwnerProvider),
    );
    expect(root.ZuraffaBootstrap, core.ZuraffaBootstrap);
    expect(root.ZuraffaBootstrap, isNot(flutter.ZuraffaBootstrap));
    expect(root.ZfaStartupReport, core.ZfaStartupReport);
    expect(root.ZfaStartupReport, isNot(flutter.ZfaStartupReport));
    expect(root.ZfaContainer, core.ZfaContainer);
    expect(root.ZfaContainer, isNot(flutter.ZfaContainer));
    expect(root.EntityQuery, notif.EntityQuery);
    expect(EntityQuery, notif.EntityQuery); // bare, via plugins.dart
  });
}
