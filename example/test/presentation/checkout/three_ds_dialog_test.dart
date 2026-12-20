import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_webview/src/domain/ports/profile_store_key_resolver.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/three_ds.dart';
import 'package:zuraffa_commerce_example/src/presentation/checkout/three_ds_dialog.dart';

final class _Resolver implements ProfileStoreKeyResolver {
  @override
  String storeKey(String profileId, {bool incognito = false}) => profileId;
}

final class _StubWebViewPort implements WebViewPlatformPort {
  @override
  ProfileStoreKeyResolver get profileStoreKeys => _Resolver();

  @override
  Stream<Never> eventsOf(String webViewId) => const Stream<Never>.empty();

  @override
  Future<Result<WebViewHandle, AppFailure>> createView(
    CreateWebViewIntent intent, {
    required String requestId,
    required ZfaContext context,
  }) async => Ok(WebViewHandle.fromTrusted(id: 'w1'));

  @override
  Future<Result<WebViewHandle, AppFailure>> disposeView(
    DisposeWebViewIntent intent, {
    required String requestId,
    required ZfaContext context,
  }) async => Ok(WebViewHandle.fromTrusted(id: 'w1'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final challenge = ThreeDsChallenge(
    acsUrl: Uri.parse('https://acs.example.test/3ds/co-1'),
    paymentRef: 'pay-co-1',
    amount: const ZfaMoney(amountMinor: 12999, currencyCode: 'USD'),
  );

  /// Opens the dialog and returns the future its verdict completes.
  Future<Future<ThreeDsVerdict?>> open(WidgetTester tester) async {
    Future<ThreeDsVerdict?>? verdict;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => verdict = showDialog<ThreeDsVerdict>(
              context: context,
              builder: (_) => ThreeDsChallengeDialog(challenge: challenge),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return verdict!;
  }

  testWidgets('the mock surface shows the bank page and the amount', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ThreeDsChallengeDialog(challenge: challenge)),
    );

    expect(find.text('3-D Secure'), findsOneWidget);
    expect(
      find.text('Bank page: https://acs.example.test/3ds/co-1'),
      findsOneWidget,
    );
    expect(find.text('12999 USD'), findsOneWidget);
  });

  testWidgets('Approve closes the sheet with the approved verdict', (
    tester,
  ) async {
    final verdict = await open(tester);

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.text('3-D Secure'), findsNothing);
    expect(await verdict, ThreeDsVerdict.approved);
  });

  testWidgets('Decline closes the sheet with the declined verdict', (
    tester,
  ) async {
    final verdict = await open(tester);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();

    expect(find.text('3-D Secure'), findsNothing);
    expect(await verdict, ThreeDsVerdict.declined);
  });

  testWidgets(
    'the issuer page renders through the WebView when a port is given',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ThreeDsChallengeDialog(
            challenge: challenge,
            webViewPort: _StubWebViewPort(),
            surfaceBuilder: (context, handle) => const Text('issuer surface'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('issuer surface'), findsOneWidget);
    },
  );
}
