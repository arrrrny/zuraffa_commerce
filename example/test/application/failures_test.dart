import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/failures.dart';

void main() {
  group('typed failure mapping', () {
    test('U1 a permission denial names the denied capability', () {
      final failure = permissionDenied('camera');

      expect(failure.message, contains('camera'));
      expect(failure.code, 'permission_denied');
      expect(failure, isA<PolicyDeniedFailure>());
    });

    test('U2 an authorization failure names the required role', () {
      final failure = unauthorized('storeAdmin');

      expect(failure.message, contains('storeAdmin'));
      expect(failure.code, 'unauthorized');
      expect(failure, isA<PolicyDeniedFailure>());
    });

    test('U3 a storage failure names the operation and keeps its cause', () {
      final failure = storageFailed('upload galleryImage', 'socket closed');

      expect(failure.message, contains('upload galleryImage'));
      expect(failure.message, contains('socket closed'));
      expect(failure, isA<StorageFailure>());
    });

    test('U4 a validation failure names the row number and reason', () {
      final failure = invalidRow(7, 'missing price');

      expect(failure.message, contains('7'));
      expect(failure.message, contains('missing price'));
      expect(failure, isA<BoundaryViolationFailure>());
    });
  });
}
