import 'package:zuraffa_commerce/commerce.dart';

/// The verdict a 3DS challenge returns.
enum ThreeDsVerdict { approved, declined }

/// The challenge the payment step opens in the 3DS WebView.
///
/// [paymentRef] is the idempotency key of the charge: a resumed checkout
/// re-opens the challenge with the same ref, so a bank that already approved
/// it answers the replay instead of charging twice.
final class ThreeDsChallenge {
  const ThreeDsChallenge({
    required this.acsUrl,
    required this.paymentRef,
    required this.amount,
  });

  /// The issuer's Access Control Server page the WebView loads.
  final Uri acsUrl;

  /// The idempotency key of the payment this challenge authorizes.
  final String paymentRef;

  /// The amount under challenge, already market-formatted by the caller.
  final ZfaMoney amount;
}

/// The 3DS verification seam.
///
/// The checkout depends on this port; the WebView adapter implements it by
/// loading [ThreeDsChallenge.acsUrl] in an embedded WebView and reading the
/// bank's verdict. Headless hosts and tests use
/// [ScriptedThreeDsChallenge].
abstract interface class ThreeDsChallengePort {
  /// Runs [challenge] to a verdict.
  ///
  /// A dismissed challenge answers a typed [AppFailure] (never a verdict),
  /// which leaves the checkout journaled and resumable.
  Future<Result<ThreeDsVerdict, AppFailure>> verify(ThreeDsChallenge challenge);
}

/// The mock-first verifier: one scripted verdict per challenge.
///
/// It is both the headless adapter and the test double, so the flow tests
/// drive the exact port the app drives.
final class ScriptedThreeDsChallenge implements ThreeDsChallengePort {
  ScriptedThreeDsChallenge({
    List<ThreeDsVerdict> verdicts = const <ThreeDsVerdict>[
      ThreeDsVerdict.approved,
    ],
    this.failure,
  }) : _verdicts = List<ThreeDsVerdict>.of(verdicts);

  final List<ThreeDsVerdict> _verdicts;

  /// When set, every challenge answers this failure instead of a verdict.
  final AppFailure? failure;

  /// Every challenge the verifier was asked to run, in order.
  final List<ThreeDsChallenge> challenges = <ThreeDsChallenge>[];

  @override
  Future<Result<ThreeDsVerdict, AppFailure>> verify(
    ThreeDsChallenge challenge,
  ) async {
    challenges.add(challenge);
    final failure = this.failure;
    if (failure != null) return Err(failure);
    final verdict = _verdicts.isEmpty
        ? ThreeDsVerdict.approved
        : _verdicts.removeAt(0);
    return Ok(verdict);
  }
}
