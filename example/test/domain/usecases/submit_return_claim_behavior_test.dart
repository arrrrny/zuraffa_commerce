import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_return_claim_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/return_claim/return_claim.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/submit_return_claim_intent/submit_return_claim_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/submit_return_claim.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// A store adapter that answers [readValue] for any key, so a use case over a
/// composite-key entity is exercised on both arms: a real store can never
/// address a composite row by the plain `String` id the generated repository
/// contract expects.
final class _ScriptedAdapter<T extends ZorphyEntityBase<Object?>>
    implements ZfaStoreAdapter<T> {
  _ScriptedAdapter(this.descriptor, {this.readValue});

  @override
  final ZorphyEntityDescriptor<T> descriptor;

  T? readValue;
  bool readFails = false;

  @override
  Future<Result<T?, AppFailure>> read(Object key) async => readFails
      ? Err(AppFailure.storage(message: 'read broke'))
      : Ok(readValue);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ZfaContext context;

  setUp(() {
    context = ZfaContext.root();
  });

  group('SubmitReturnClaimUseCase', () {
    test('happy path: valid intent returns Ok(expected claim)', () async {
      final adapter = _ScriptedAdapter<ReturnClaim>(ReturnClaim.descriptor)
        ..readValue = ReturnClaim.fromTrusted(
          orderId: 'order-1',
          claimId: 'claim-1',
          reason: 'damaged',
          status: 'submitted',
        );
      final useCase = SubmitReturnClaimUseCase(
        StoreReturnClaimDataSource(adapter),
      );

      final result = await useCase.call(
        SubmitReturnClaimIntent(orderId: 'order-1', reason: 'damaged'),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.status, 'submitted');
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = _ScriptedAdapter<ReturnClaim>(ReturnClaim.descriptor);
      final faults = FaultInjectingStoreAdapter<ReturnClaim>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = SubmitReturnClaimUseCase(
        StoreReturnClaimDataSource(faults),
      );

      final result = await useCase.call(
        SubmitReturnClaimIntent(orderId: 'order-1', reason: 'damaged'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.code, 'store.io');
    });

    test(
      'cancellation: pre-cancelled ZfaContext returns Err(CancelledFailure)',
      () async {
        final adapter = _ScriptedAdapter<ReturnClaim>(ReturnClaim.descriptor)
          ..readValue = ReturnClaim.fromTrusted(
            orderId: 'order-1',
            claimId: 'claim-1',
            reason: 'damaged',
            status: 'submitted',
          );
        final useCase = SubmitReturnClaimUseCase(
          StoreReturnClaimDataSource(adapter),
        );
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          SubmitReturnClaimIntent(orderId: 'order-1', reason: 'damaged'),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing order id returns Err(notFound)', () async {
      final adapter = _ScriptedAdapter<ReturnClaim>(ReturnClaim.descriptor);
      final useCase = SubmitReturnClaimUseCase(
        StoreReturnClaimDataSource(adapter),
      );

      final result = await useCase.call(
        SubmitReturnClaimIntent(orderId: 'missing', reason: 'damaged'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
