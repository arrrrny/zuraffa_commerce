import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../domain/domain.dart';

/// Surfaces a failed notification queue write to the shopper.
///
/// Queueing a demo notification is best-effort: a failure never interrupts
/// the screen that triggered it, it only shows the typed message - and only
/// while the triggering widget is still mounted.
void showQueueFeedback(
  BuildContext context,
  Result<NotificationItem, AppFailure> queued,
) {
  if (queued case Err(:final failure)) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failure.message)));
  }
}
