import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Aggregates the live services into a [DashboardSnapshot].
///
/// The fleet `FeatureFlagService` / `AppVersionGateService` (and the breaker
/// and connectivity state) are wired into these seams by the app composition,
/// so this class stays a pure summarizer.
final class DashboardService {
  DashboardService({
    required this.trackedFlags,
    required this.flagEnabled,
    required this.setFlag,
    required this.versionGate,
    required this.breakerState,
    required this.connectivity,
    required this.walPending,
    required this.outboxPending,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final List<String> trackedFlags;
  final bool Function(String flag) flagEnabled;
  final Future<Result<bool, AppFailure>> Function(String flag, bool enabled)
  setFlag;
  final String Function() versionGate;
  final String Function() breakerState;
  final String Function() connectivity;
  final int Function() walPending;
  final int Function() outboxPending;
  final DateTime Function() _clock;
  int _next = 0;

  /// Captures the current state of every summarized service.
  ///
  /// [context] is optional until this in-memory summary observes cancellation
  /// or telemetry; a caller may still pass its context.
  Result<DashboardSnapshot, AppFailure> snapshot([ZfaContext? context]) => Ok(
    DashboardSnapshot.fromTrusted(
      snapshotId: 'snap-${_next++}',
      capturedAt: _clock(),
      featureFlags: [
        for (final flag in trackedFlags) '$flag=${flagEnabled(flag)}',
      ],
      appVersionGate: versionGate(),
      circuitBreakerState: breakerState(),
      connectivity: connectivity(),
      walPending: walPending(),
      outboxPending: outboxPending(),
    ),
  );

  /// Flips [flag] through the flag service and reports its new value.
  ///
  /// [context] is optional until this in-memory write observes cancellation or
  /// telemetry; a caller may still pass its context.
  Future<Result<bool, AppFailure>> toggleFlag(
    String flag, [
    ZfaContext? context,
  ]) => setFlag(flag, !flagEnabled(flag));
}
