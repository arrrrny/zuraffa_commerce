import 'dart:isolate';

import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/failures.dart';

/// The host's isolate entry signature (see `AgentIsolateHost.spawn`).
typedef AgentSpawner = Future<Isolate?> Function(
  void Function(AgentIsolateBootstrap) entryPoint,
  AgentIsolateBootstrap bootstrap,
);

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
  });

  final Agent agent;
  final String sessionId;
  final ZfaStore uiStore;
  final ZfaStore workerStore;

  /// The host/worker spawn parameters: the mock-first defaults, overridable
  /// when a real spawner is injected.
  final String workingDirectory;
  final String modelId;
  final String providerId;

  AgentIsolateHost? _host;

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
  }) async {
    try {
      final worker = AgentIsolateWorker(
        agent: agent,
        store: workerStore,
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        modelId: modelId,
        providerId: providerId,
      );
      _host = await AgentIsolateHost.spawn(
        store: uiStore,
        context: context ?? ZfaContext.root(),
        sessionId: sessionId,
        workingDirectory: workingDirectory,
        modelId: modelId,
        providerId: providerId,
        entryPoint: worker.start,
        spawner: spawner ?? _inProcessSpawner,
      );
      return const Ok<void, AppFailure>(null);
    } on Object catch (error) {
      return Err(agentFailed('gateway start: $error'));
    }
  }

  /// Sends [prompt] to the agent loop and waits for the turn to finish.
  Future<Result<void, AppFailure>> ask(String prompt) async {
    final host = _host;
    if (host == null) return Err(agentFailed('gateway not started'));
    try {
      await host.prompt(prompt);
      return const Ok<void, AppFailure>(null);
    } on Object catch (error) {
      return Err(agentFailed('prompt failed: $error'));
    }
  }

  /// Tears the host down.
  Future<void> close() async {
    await _host?.close();
    _host = null;
  }
}
