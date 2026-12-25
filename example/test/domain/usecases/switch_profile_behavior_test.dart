import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_customer_profile_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/customer_profile/customer_profile.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/switch_profile_intent/switch_profile_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/switch_profile.dart';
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

  group('SwitchProfileUseCase', () {
    test('happy path: valid intent returns Ok(expected profile)', () async {
      final adapter =
          _ScriptedAdapter<CustomerProfile>(CustomerProfile.descriptor)
            ..readValue = CustomerProfile.fromTrusted(
              tenantId: 'tenant-a',
              customerId: 'customer-1',
              displayName: 'Ada',
              email: 'ada@example.com',
            );
      final useCase = SwitchProfileUseCase(
        StoreCustomerProfileDataSource(adapter),
      );

      final result = await useCase.call(
        SwitchProfileIntent(tenantId: 'tenant-a', customerId: 'customer-1'),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.displayName, 'Ada');
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = _ScriptedAdapter<CustomerProfile>(
        CustomerProfile.descriptor,
      );
      final faults = FaultInjectingStoreAdapter<CustomerProfile>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = SwitchProfileUseCase(
        StoreCustomerProfileDataSource(faults),
      );

      final result = await useCase.call(
        SwitchProfileIntent(tenantId: 'tenant-a', customerId: 'customer-1'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.code, 'store.io');
    });

    test(
      'cancellation: pre-cancelled ZfaContext returns Err(CancelledFailure)',
      () async {
        final adapter =
            _ScriptedAdapter<CustomerProfile>(CustomerProfile.descriptor)
              ..readValue = CustomerProfile.fromTrusted(
                tenantId: 'tenant-a',
                customerId: 'customer-1',
                displayName: 'Ada',
                email: 'ada@example.com',
              );
        final useCase = SwitchProfileUseCase(
          StoreCustomerProfileDataSource(adapter),
        );
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          SwitchProfileIntent(tenantId: 'tenant-a', customerId: 'customer-1'),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing tenant id returns Err(notFound)', () async {
      final adapter = _ScriptedAdapter<CustomerProfile>(
        CustomerProfile.descriptor,
      );
      final useCase = SwitchProfileUseCase(
        StoreCustomerProfileDataSource(adapter),
      );

      final result = await useCase.call(
        SwitchProfileIntent(tenantId: 'missing', customerId: 'customer-1'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
