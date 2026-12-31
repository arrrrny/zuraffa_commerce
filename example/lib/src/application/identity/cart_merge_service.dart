import 'dart:async';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Merges an anonymous guest cart into the authenticated customer cart
/// exactly once per guest session, journaled in [CartMergeRecord].
///
/// The journal is the idempotency key: a retry of the same sign-in reads the
/// existing record and answers `alreadyMerged` instead of merging twice.
final class CartMergeService {
  CartMergeService(this._journal);

  final ZfaStoreAdapter<CartMergeRecord> _journal;

  Future<void> _tail = Future<void>.value();

  /// Runs [action] after every previously queued cart mutation completed.
  ///
  /// Cart mutations (merge, add-to-cart, ...) share one FIFO tail so a merge
  /// can never interleave with one and lose a line.
  ///
  /// [context] is optional until the queue observes cancellation or telemetry;
  /// a caller may still pass its context.
  Future<Result<T, AppFailure>> serialized<T>(
    Future<Result<T, AppFailure>> Function() action, [
    ZfaContext? context,
  ]) {
    final completer = Completer<Result<T, AppFailure>>();
    _tail = _tail.then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  /// Merges [guestLines] into [customerLines] once for [guestSessionId].
  ///
  /// Variants the catalog no longer knows are dropped and named in the
  /// record. A repeated merge answers the existing record unchanged.
  Future<Result<({List<CartLine> merged, CartMergeRecord record}), AppFailure>>
  merge({
    required String guestSessionId,
    required String customerId,
    required DateTime now,
    required List<CartLine> guestLines,
    required List<CartLine> customerLines,
    required bool Function(String variantKey) variantExists,
    required ZfaContext context,
  }) => serialized(() async {
    final existing = await _journal.read(guestSessionId);
    switch (existing) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value != null) {
          return Ok((
            merged: customerLines,
            record: value.copyWith(outcome: 'alreadyMerged'),
          ));
        }
    }

    if (guestLines.isEmpty) {
      return Ok((
        merged: customerLines,
        record: CartMergeRecord.fromTrusted(
          guestSessionId: guestSessionId,
          customerId: customerId,
          mergedAt: now,
          mergedLineCount: 0,
          droppedVariantKeys: const <String>[],
          outcome: 'noGuestCart',
        ),
      ));
    }

    final byVariant = <String, CartLine>{
      for (final line in customerLines) line.variantKey: line,
    };
    final dropped = <String>[];
    var mergedCount = 0;
    for (final guest in guestLines) {
      if (!variantExists(guest.variantKey)) {
        dropped.add(guest.variantKey);
        continue;
      }
      final current = byVariant[guest.variantKey];
      byVariant[guest.variantKey] = current == null
          ? guest
          : CartLine.fromTrusted(
              cartId: current.cartId,
              variantKey: current.variantKey,
              quantity: current.quantity + guest.quantity,
              unitPrice: current.unitPrice,
            );
      mergedCount++;
    }

    final record = CartMergeRecord.fromTrusted(
      guestSessionId: guestSessionId,
      customerId: customerId,
      mergedAt: now,
      mergedLineCount: mergedCount,
      droppedVariantKeys: dropped,
      outcome: 'merged',
    );
    // The journal write is a compare-and-set, so the check above and this
    // write are atomic even across service instances sharing the journal.
    final written = await _journal.compareAndSet(
      guestSessionId,
      (current) => current == null,
      (_) => record,
    );
    switch (written) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: null):
        // Another writer committed the merge between our read and write.
        final existing = await _journal.read(guestSessionId);
        switch (existing) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            if (value == null) {
              return Err(
                AppFailure.storage(
                  message: 'cart merge journal lost $guestSessionId',
                ),
              );
            }
            return Ok((
              merged: customerLines,
              record: value.copyWith(outcome: 'alreadyMerged'),
            ));
        }
      case Ok():
    }
    return Ok((merged: byVariant.values.toList(), record: record));
  }, context);
}
