import 'dart:isolate';

import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/failures.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// The host's isolate entry signature (see `AgentIsolateHost.spawn`).
typedef AgentSpawner = Future<Isolate?> Function(
  void Function(AgentIsolateBootstrap) entryPoint,
  AgentIsolateBootstrap bootstrap,
);

/// The host operations the gateway drives.
///
/// [AgentIsolateHost] is the real implementation; the port exists so a test
/// can hand over a host whose prompt or close fails, which the real host's
/// own error handling otherwise makes unreachable.
abstract interface class AgentHostPort {
  /// Sends one prompt and completes when the run settles.
  Future<void> prompt(Object input);

  /// Tears the host down.
  Future<void> close();
}

/// Adapts the fleet [AgentIsolateHost] to [AgentHostPort].
final class _IsolateHostPort implements AgentHostPort {
  _IsolateHostPort(this._host);

  final AgentIsolateHost _host;

  @override
  Future<void> prompt(Object input) => _host.prompt(input);

  @override
  Future<void> close() => _host.close();
}

/// Runs a pi [Agent] over the isolate host and exposes it as typed results.
final class AgentGateway {
  AgentGateway({
    required this.agent,
    required this.sessionId,
    required this.uiStore,
    required this.workerStore,
    this.workingDirectory = '/work',
    this.modelId = 'mock-model',
    this.providerId = 'mock',
    this.telemetry,
    AgentHostPort? host,
  }) {
    _host = host;
  }

  final Agent agent;
  final String sessionId;
  final ZfaStore uiStore;
  final ZfaStore workerStore;
  final Telemetry? telemetry;

  /// The host/worker spawn parameters: the mock-first defaults, overridable
  /// when a real spawner is injected.
  final String workingDirectory;
  final String modelId;
  final String providerId;

  AgentHostPort? _host;

  static Future<Isolate?> _inProcessSpawner(
    void Function(AgentIsolateBootstrap) entryPoint,
    AgentIsolateBootstrap bootstrap,
  ) async {
    entryPoint(bootstrap);
    return null;
  }

  /// Spawns the host/worker pair. [spawner] defaults to in-process.
  Future<Result<void, AppFailure>> start({
    ZfaContext? context,
    AgentSpawner? spawner,
  }) => tracedResult(telemetry, 'agent.gateway.start', () async {
    if (_host != null) return const Ok<void, AppFailure>(null);
    try {
      final worker = AgentIsolateWorker(
        agent: agent,
        store: workerStore,
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        modelId: modelId,
        providerId: providerId,
      );
      _host = _IsolateHostPort(
        await AgentIsolateHost.spawn(
          store: uiStore,
          context: context ?? ZfaContext.root(),
          sessionId: sessionId,
          workingDirectory: workingDirectory,
          modelId: modelId,
          providerId: providerId,
          entryPoint: worker.start,
          spawner: spawner ?? _inProcessSpawner,
        ),
      );
      return const Ok<void, AppFailure>(null);
    } on Object catch (error) {
      return Err(agentFailed('gateway start: $error'));
    }
  }, attributes: <String, String>{'agent.session_id': sessionId});

  /// Sends [prompt] to the agent loop and waits for the turn to finish.
  Future<Result<void, AppFailure>> ask(String prompt) =>
      tracedResult(telemetry, 'agent.gateway.ask', () async {
        final host = _host;
        if (host == null) return Err(agentFailed('gateway not started'));
        try {
          await host.prompt(prompt);
          return const Ok<void, AppFailure>(null);
        } on Object catch (error) {
          return Err(agentFailed('prompt failed: $error'));
        }
      }, attributes: <String, String>{'agent.session_id': sessionId});

  /// Tears the host down.
  ///
  /// The host is released before it is closed: a close that throws must not
  /// leave a dead host behind, or [start]'s already-started short-circuit
  /// would make the gateway unusable while [ask] kept driving the failed host.
  Future<void> close() async {
    final span = telemetry?.span('agent.gateway.close');
    final host = _host;
    _host = null;
    try {
      await host?.close();
      span?.end();
    } on Object {
      span?.end(status: 'error');
      rethrow;
    }
  }
}
