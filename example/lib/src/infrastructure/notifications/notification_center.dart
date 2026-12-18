import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Queues notifications and routes a tap exactly once.
///
/// [onNavigate] receives the resolved location (for example
/// `/orders/<id>` or `/product/<slug>`) so routing stays with the app's
/// Navigator 2.0 table.
final class NotificationCenter {
  NotificationCenter({required this.inbox, required this.onNavigate});

  final ZfaStoreAdapter<NotificationItem> inbox;
  final void Function(String location) onNavigate;
  int _next = 0;

  /// The in-app location a notification kind points at.
  static String locationFor(String kind, String targetRef) =>
      kind == 'shipment' ? '/orders/$targetRef' : '/product/$targetRef';

  /// Appends a notification to the inbox.
  Future<Result<NotificationItem, AppFailure>> queue({
    required String kind,
    required String targetRef,
    required String title,
    DateTime? at,
  }) async {
    final item = NotificationItem.fromTrusted(
      notificationId: 'n-${_next++}',
      kind: kind,
      targetRef: targetRef,
      title: title,
      createdAt: at ?? DateTime.now().toUtc(),
    );
    final written = await inbox.upsert(item);
    switch (written) {
      case Err(:final failure):
        return Err(failure);
      case Ok():
    }
    return Ok(item);
  }

  /// Marks the notification consumed and navigates once.
  Future<Result<NotificationItem, AppFailure>> tap(
    String notificationId,
  ) async {
    final read = await inbox.read(notificationId);
    switch (read) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value == null) {
          return Err(
            AppFailure.notFound(message: 'no notification $notificationId'),
          );
        }
        if (value.consumedAt != null) return Ok(value);
        final consumed = value.copyWith(consumedAt: DateTime.now().toUtc());
        final written = await inbox.upsert(consumed);
        switch (written) {
          case Err(:final failure):
            return Err(failure);
          case Ok():
        }
        onNavigate(locationFor(consumed.kind, consumed.targetRef));
        return Ok(consumed);
    }
  }

  /// Marks the notification read without navigating.
  Future<Result<NotificationItem, AppFailure>> dismiss(
    String notificationId,
  ) async {
    final read = await inbox.read(notificationId);
    switch (read) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value == null) {
          return Err(
            AppFailure.notFound(message: 'no notification $notificationId'),
          );
        }
        final dismissed = value.copyWith(readAt: DateTime.now().toUtc());
        final written = await inbox.upsert(dismissed);
        switch (written) {
          case Err(:final failure):
            return Err(failure);
          case Ok():
        }
        return Ok(dismissed);
    }
  }
}
