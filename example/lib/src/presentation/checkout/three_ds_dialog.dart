import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/plugins.dart'
    show WebView, WebViewPlatformPort, WebViewSurfaceBuilder;

import '../../application/checkout/three_ds.dart';

/// The 3DS challenge sheet: the issuer's page and the approve/decline
/// verdict.
///
/// With a [webViewPort] the issuer page is embedded through
/// `zuraffa_webview`; without one (a headless host, a VM test) the sheet
/// shows the documented mock surface instead, so the checkout stays fully
/// drivable offline. [surfaceBuilder] overrides the native surface in widget
/// tests.
class ThreeDsChallengeDialog extends StatelessWidget {
  const ThreeDsChallengeDialog({
    super.key,
    required this.challenge,
    this.webViewPort,
    this.surfaceBuilder,
  });

  final ThreeDsChallenge challenge;
  final WebViewPlatformPort? webViewPort;
  final WebViewSurfaceBuilder? surfaceBuilder;

  @override
  Widget build(BuildContext context) {
    final port = webViewPort;
    return AlertDialog(
      title: const Text('3-D Secure'),
      content: SizedBox(
        width: 360,
        height: 220,
        child: port == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.verified_user),
                  const SizedBox(height: 8),
                  Text('Bank page: ${challenge.acsUrl}'),
                  Text(
                    '${challenge.amount.amountMinor} '
                    '${challenge.amount.currencyCode}',
                  ),
                ],
              )
            : WebView(
                port: port,
                initialUrl: challenge.acsUrl.toString(),
                surfaceBuilder: surfaceBuilder,
              ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(ThreeDsVerdict.declined),
          child: const Text('Decline'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(ThreeDsVerdict.approved),
          child: const Text('Approve'),
        ),
      ],
    );
  }
}
