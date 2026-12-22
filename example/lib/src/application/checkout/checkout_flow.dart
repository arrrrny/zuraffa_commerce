import 'package:zuraffa_commerce/commerce.dart' hide Order;

import '../../domain/domain.dart';
import '../../infrastructure/storage/checkout_journal.dart';
import 'monetization.dart';
import 'three_ds.dart';

/// The journaled steps of a checkout, in execution order.
enum CheckoutStep { reserve, payment, grant }

extension CheckoutStepName on CheckoutStep {
  /// The WAL intent name of this step.
  String get intentName => switch (this) {
    CheckoutStep.reserve => 'checkout.reserve',
    CheckoutStep.payment => 'checkout.payment',
    CheckoutStep.grant => 'checkout.grant',
  };
}

/// A checkout to run.
final class CheckoutRequest {
  const CheckoutRequest({
    required this.checkoutId,
    required this.cartId,
    required this.lines,
    required this.total,
    this.giftCardProductId,
    this.applyVipPromo = false,
    this.idempotencyKeyOverride,
  });

  final String checkoutId;
  final String cartId;
  final List<CartLine> lines;
  final ZfaMoney total;

  /// Redeems this gift card product as part of the grant step.
  final String? giftCardProductId;

  /// Requires an active Zuraffa Plus membership for the VIP promo.
  final bool applyVipPromo;

  /// An explicit key for the payment; null derives it from [checkoutId].
  final String? idempotencyKeyOverride;

  /// The idempotency key of the payment: stable across resumes of the same
  /// checkout, so a re-opened 3DS challenge authorizes the same charge.
  ///
  /// A caller may pin it explicitly; completing the same checkout under a
  /// different key than the one its WAL already recorded is a typed conflict.
  String get idempotencyKey => idempotencyKeyOverride ?? 'idem-$checkoutId';

  /// The id of the one order this checkout can place.
  String get orderId => 'order-$checkoutId';

  /// The ACS page the 3DS WebView loads.
  Uri get acsUrl => Uri.parse('https://acs.example.test/3ds/$checkoutId');
}

/// What a finished checkout leaves behind.
final class CheckoutReceipt {
  const CheckoutReceipt({
    required this.session,
    required this.order,
    required this.giftCard,
    required this.vipUnlocked,
    required this.resumedSteps,
  });

  /// The checkout row: its step is `done` and it carries the payment ref.
  final CheckoutSession session;

  /// The exactly-once order.
  final Order order;

  /// The gift card this checkout redeemed, when one was requested.
  final GiftCardRedemption? giftCard;

  /// Whether the VIP promo was unlocked (it always is when it was asked for,
  /// because a locked membership fails the checkout).
  final bool vipUnlocked;

  /// How many pending WAL steps a crash resume replayed (0 on a fresh run).
  final int resumedSteps;
}

/// Runs a checkout as three WAL-journaled steps: reserve, payment (3DS) and
/// grant (gift card, VIP gate, order).
///
/// Every step is appended to [journal] before its side effect and committed
/// after it, so a fault at any point resumes from the WAL: committed steps are
/// skipped, a pending step whose effect landed (the journal's completion set)
/// is committed without running again, and a pending step that never ran is
/// executed. Exactly one order and one charge result from any fault point in
/// the life of the process.
///
/// The guarantee across a process restart needs the journal, the completion
/// set and the monetization ledgers to outlive the process: [journal] backed
/// by durable storage, [CheckoutJournal.completed] rebuilt from it, and the
/// purchase port keyed by the WAL record id so the store dedupes a replayed
/// charge. The example app composes all of them in memory, so it resumes
/// in-process only.
final class CheckoutFlow {
  CheckoutFlow({
    required this.journal,
    required this.placeOrder,
    required this.lockCart,
    required this.restoreCart,
    required this.now,
  });

  final CheckoutJournal journal;

  /// Upserts the order for [orderId] and returns it. It is called at most
  /// once per checkout in a run, and again only to rebuild an already
  /// committed order on a resume, so it must be idempotent by id.
  final Order Function({
    required String orderId,
    required String checkoutId,
    required ZfaMoney total,
    required DateTime placedAt,
  })
  placeOrder;

  /// Marks the cart busy while the checkout owns it.
  final void Function() lockCart;

  /// Releases the cart: the shopper can edit it again.
  final void Function() restoreCart;

  final DateTime Function() now;

  /// Runs (or resumes) the checkout described by [request].
  ///
  /// [context] is the caller's context: its trace id, deadline and
  /// cancellation reach every service this flow calls.
  Future<Result<CheckoutReceipt, AppFailure>> run(
    CheckoutRequest request, {
    required ThreeDsChallengePort threeDs,
    required MonetizationService monetization,
    required ZfaContext context,
  }) async {
    try {
      return await _run(
        request,
        threeDs: threeDs,
        monetization: monetization,
        context: context,
      );
    } on AppFailure catch (failure) {
      return Err(failure);
    } on Object catch (error, stackTrace) {
      return Err(AppFailure.from(error, stackTrace));
    }
  }

  Future<Result<CheckoutReceipt, AppFailure>> _run(
    CheckoutRequest request, {
    required ThreeDsChallengePort threeDs,
    required MonetizationService monetization,
    required ZfaContext context,
  }) async {
    final state = _RunState(request);
    var resumed = 0;

    // Resume first: a crash mid-flow left records behind.
    for (final record in await journal.records()) {
      final recordedKey = record.wirePayload['idempotencyKey'];
      if (recordedKey is String && recordedKey != request.idempotencyKey) {
        return Err(
          AppFailure.conflict(
            message:
                'This checkout already runs under idempotency key '
                '"$recordedKey", not "${request.idempotencyKey}".',
            code: 'checkout.idempotency_conflict',
          ),
        );
      }
      if (record.intentName == cancelIntentName &&
          record.wirePayload['checkoutId'] == request.checkoutId) {
        return Err(
          AppFailure.cancelled(
            message: 'This checkout was cancelled.',
            code: 'checkout_cancelled',
          ),
        );
      }
      if (record.wirePayload['checkoutId'] != request.checkoutId) continue;
      final step = _stepOf(record.intentName);
      if (step == null) continue;
      if (record.status == ZfaWalStatus.committed) {
        state.apply(record, monetization: monetization, context: context);
        state.done.add(step);
        continue;
      }
      final result = await _execute(
        record,
        step,
        state,
        threeDs,
        monetization,
        context,
      );
      switch (result) {
        case Err(:final failure):
          return Err(failure);
        case Ok():
          resumed++;
      }
    }

    // Then the remaining steps, in order.
    for (final step in CheckoutStep.values) {
      if (state.done.contains(step)) continue;
      final record = await journal.enqueue(
        step.intentName,
        state.payloadFor(step),
      );
      final result = await _execute(
        record,
        step,
        state,
        threeDs,
        monetization,
        context,
      );
      switch (result) {
        case Err(:final failure):
          return Err(failure);
        case Ok():
          break;
      }
    }

    // Every step succeeded to reach here, so a resumed grant that already
    // placed the order is rebuilt: placeOrder is idempotent by id and returns
    // the same row instead of a second one.
    final order =
        state.order ??
        placeOrder(
          orderId: request.orderId,
          checkoutId: request.checkoutId,
          total: request.total,
          placedAt: now(),
        );
    return Ok(
      CheckoutReceipt(
        session: state.session.copyWith(
          step: 'done',
          paymentRef: state.paymentRef,
        ),
        order: order,
        giftCard: state.giftCard,
        vipUnlocked: state.vipUnlocked,
        resumedSteps: resumed,
      ),
    );
  }

  /// The intent a cancelled checkout is retired under.
  static const String cancelIntentName = 'checkout.cancel';

  /// Cancels [checkoutId]: restores the cart, records the cancel and closes
  /// the journal.
  ///
  /// Closing commits every pending record unrun, and the cancel record makes
  /// a later run of the same checkout refuse instead of placing its order.
  Future<void> cancel(String checkoutId) async {
    restoreCart();
    await journal.enqueue(cancelIntentName, <String, Object?>{
      'checkoutId': checkoutId,
    });
    await journal.close();
  }

  Future<Result<void, AppFailure>> _execute(
    ZfaWalRecord record,
    CheckoutStep step,
    _RunState state,
    ThreeDsChallengePort threeDs,
    MonetizationService monetization,
    ZfaContext context,
  ) async {
    if (journal.completed.contains(record.recordId)) {
      // The side effect landed before the crash: commit the marker only.
      await journal.commit(record);
      state.apply(record, monetization: monetization, context: context);
      state.done.add(step);
      return const Ok<void, AppFailure>(null);
    }
    final result = switch (step) {
      CheckoutStep.reserve => _reserve(state),
      CheckoutStep.payment => _pay(record, state, threeDs),
      CheckoutStep.grant => _grant(record, state, monetization, context),
    };
    switch (await result) {
      case Err(:final failure):
        return Err(failure);
      case Ok():
        journal.completed.add(record.recordId);
        await journal.commit(record);
        state.apply(record, monetization: monetization, context: context);
        state.done.add(step);
        return const Ok<void, AppFailure>(null);
    }
  }

  Future<Result<void, AppFailure>> _reserve(_RunState state) async {
    lockCart();
    return const Ok<void, AppFailure>(null);
  }

  Future<Result<void, AppFailure>> _pay(
    ZfaWalRecord record,
    _RunState state,
    ThreeDsChallengePort threeDs,
  ) async {
    final challenge = ThreeDsChallenge(
      acsUrl: Uri.parse(record.wirePayload['acsUrl']! as String),
      paymentRef: record.wirePayload['paymentRef']! as String,
      amount: state.request.total,
    );
    final verdict = await threeDs.verify(challenge);
    switch (verdict) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: ThreeDsVerdict.declined):
        restoreCart();
        return Err(
          AppFailure.cancelled(
            message: 'The 3DS challenge was declined.',
            code: 'three_ds_declined',
          ),
        );
      case Ok(value: ThreeDsVerdict.approved):
        state.paymentRef = challenge.paymentRef;
        return const Ok<void, AppFailure>(null);
    }
  }

  Future<Result<void, AppFailure>> _grant(
    ZfaWalRecord record,
    _RunState state,
    MonetizationService monetization,
    ZfaContext context,
  ) async {
    final giftCardProductId =
        record.wirePayload['giftCardProductId'] as String?;
    if (giftCardProductId != null) {
      final redeemed = await monetization.redeemGiftCard(
        giftCardProductId,
        // The WAL record is the idempotency key: a retried grant step
        // redeems the same card instead of buying it again.
        idempotencyKey: record.recordId,
        context: context,
      );
      switch (redeemed) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          state.giftCard = value;
      }
    }
    if (record.wirePayload['applyVipPromo'] == true) {
      final gate = await monetization.requireZuraffaPlus(context);
      switch (gate) {
        case Err(:final failure):
          return Err(failure);
        case Ok():
          state.vipUnlocked = true;
      }
    }
    state.order = placeOrder(
      orderId: record.wirePayload['orderId']! as String,
      checkoutId: state.request.checkoutId,
      total: state.request.total,
      placedAt: now(),
    );
    return const Ok<void, AppFailure>(null);
  }

  /// The step an intent name names, or null when the record is not a
  /// checkout step.
  static CheckoutStep? _stepOf(String intentName) {
    for (final step in CheckoutStep.values) {
      if (step.intentName == intentName) return step;
    }
    return null;
  }
}

/// The mutable progress of one run, rebuilt from the WAL on a resume.
final class _RunState {
  _RunState(this.request)
    : session = CheckoutSession.fromTrusted(
        checkoutId: request.checkoutId,
        cartId: request.cartId,
        step: 'reserve',
        idempotencyKey: request.idempotencyKey,
        paymentRef: null,
      );

  final CheckoutRequest request;
  final Set<CheckoutStep> done = <CheckoutStep>{};
  CheckoutSession session;
  String? paymentRef;
  Order? order;
  GiftCardRedemption? giftCard;
  bool vipUnlocked = false;

  /// The WAL payload of [step]: everything a resume needs to rebuild the
  /// step's inputs without the original closures.
  Map<String, Object?> payloadFor(CheckoutStep step) => switch (step) {
    CheckoutStep.reserve => <String, Object?>{
      'checkoutId': request.checkoutId,
      'cartId': request.cartId,
      'totalMinor': request.total.amountMinor,
      'currency': request.total.currencyCode,
      'lineCount': request.lines.length,
    },
    CheckoutStep.payment => <String, Object?>{
      'checkoutId': request.checkoutId,
      'idempotencyKey': request.idempotencyKey,
      'paymentRef': 'pay-${request.checkoutId}',
      'acsUrl': request.acsUrl.toString(),
      'amountMinor': request.total.amountMinor,
      'currency': request.total.currencyCode,
    },
    CheckoutStep.grant => <String, Object?>{
      'checkoutId': request.checkoutId,
      'orderId': request.orderId,
      'paymentRef': paymentRef,
      'giftCardProductId': request.giftCardProductId,
      'applyVipPromo': request.applyVipPromo,
    },
  };

  /// Restores the state a committed [record] recorded.
  void apply(
    ZfaWalRecord record, {
    MonetizationService? monetization,
    required ZfaContext context,
  }) {
    switch (record.intentName) {
      case 'checkout.payment':
        final ref = record.wirePayload['paymentRef'];
        if (ref is String) {
          paymentRef = ref;
          session = session.copyWith(step: 'grant', paymentRef: ref);
        }
      case 'checkout.grant':
        // A committed grant proves its effects landed: the VIP gate passed,
        // and the gift-card redemption is the ledger entry keyed by the WAL
        // record id (the grant step's idempotency key).
        if (record.wirePayload['applyVipPromo'] == true) vipUnlocked = true;
        if (record.wirePayload['giftCardProductId'] is String) {
          giftCard = monetization
              ?.redemptionFor(record.recordId, context)
              .valueOrNull;
        }
    }
  }
}
