import 'package:zuraffa_commerce/commerce.dart';

/// Typed failure mapping for the ZC-004 seams onto the fleet [AppFailure].

AppFailure permissionDenied(String capability, {String? detail}) =>
    AppFailure.policyDenied(
      message: detail == null
          ? 'permission denied: $capability'
          : 'permission denied: $capability ($detail)',
      code: 'permission_denied',
    );

AppFailure unauthorized(String requiredRole) => AppFailure.policyDenied(
  message: 'unauthorized: requires role $requiredRole',
  code: 'unauthorized',
);

AppFailure storageFailed(String operation, Object cause) => AppFailure.storage(
  message: 'storage $operation failed: $cause',
  code: 'storage_failed',
);

AppFailure invalidRow(int row, String reason) => AppFailure.boundaryViolation(
  message: 'row $row: $reason',
  violations: [
    FieldViolation(path: '/row/$row', expected: reason, actual: 'invalid'),
  ],
);

AppFailure agentFailed(String cassetteOrTool) => AppFailure.unexpected(
  message: 'agent failed: $cassetteOrTool',
  code: 'agent.failed',
);

AppFailure sandboxTimeout(String rule) => AppFailure.timeout(
  message: 'sandbox timeout: rule $rule',
  code: 'sandbox.timeout',
);

AppFailure studioInvalid(String path) => AppFailure.boundaryViolation(
  message: 'invalid document at $path',
  violations: [
    FieldViolation(path: path, expected: 'valid node', actual: 'invalid'),
  ],
);

AppFailure scanFailed(String kind) => AppFailure.unexpected(
  message: 'scan $kind failed',
  code: 'scan.failed',
);
