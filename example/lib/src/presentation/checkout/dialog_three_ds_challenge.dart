import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/checkout/three_ds.dart';
import 'three_ds_dialog.dart';

/// Bridges the checkout's 3DS port to the challenge dialog.
class DialogThreeDsChallenge implements ThreeDsChallengePort {
  DialogThreeDsChallenge(this._context);

  final BuildContext _context;

  @override
  Future<Result<ThreeDsVerdict, AppFailure>> verify(
    ThreeDsChallenge challenge,
  ) async {
    final verdict = await showDialog<ThreeDsVerdict>(
      context: _context,
      builder: (_) => ThreeDsChallengeDialog(challenge: challenge),
    );
    if (verdict == null) {
      return Err(
        AppFailure.cancelled(
          message: 'The 3DS challenge was dismissed.',
          code: 'three_ds_dismissed',
        ),
      );
    }
    return Ok(verdict);
  }
}
