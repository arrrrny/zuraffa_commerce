import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/agent/agent_gateway.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

final class _ThrowingHost implements AgentHostPort {
  @override
  Future<void> prompt(Object input) async => throw StateError('prompt boom');

  @override
  Future<void> close() async => throw StateError('close boom');
}

void main() {
  const sessionId = 's1';

  ZfaStore store() => ZfaStore(
    registry: ZfaTypeRegistry([
      AgentSessionDocument.descriptor,
      ToolExecutionRecord.descriptor,
    ]),
  );

  MockPiProvider provider() => MockPiProvider(
    turns: [
      MockTurn.text(
        'hello shopper',
        usage: const Usage(inputTokens: 3, outputTokens: 1),
      ),
    ],
  );

  AgentGateway gatewayWith(MockPiProvider provider) => AgentGateway(
    agent: Agent(
      streamFn: (context, config) =>
          turnLoop(context, config, streamFn: provider.call),
      tools: const <AgentTool<dynamic, dynamic>>[],
    ),
    sessionId: sessionId,
    uiStore: store(),
    workerStore: store(),
  );

  tearDown(AgentXray.detach);

  test(
    'U5 the same prompt on the same cassette yields the same turn',
    () async {
      AgentXray.attach(sessionId: sessionId);
      final first = gatewayWith(provider());
      await first.start();
      await first.ask('one');
      final firstSession = XrayTestClient.inProcess().sessions().single;
      await first.close();
      AgentXray.detach();

      AgentXray.attach(sessionId: sessionId);
      final second = gatewayWith(provider());
      await second.start();
      await second.ask('one');
      final secondSession = XrayTestClient.inProcess().sessions().single;
      await second.close();

      expect(secondSession['turnCount'], firstSession['turnCount']);
      expect(secondSession['inputTokens'], firstSession['inputTokens']);
      expect(secondSession['outputTokens'], firstSession['outputTokens']);
    },
  );

  test('U44 gateway operations emit spans with statuses', () async {
    final telemetry = Telemetry();
    AgentXray.attach(sessionId: sessionId);
    final gateway = AgentGateway(
      agent: Agent(
        streamFn: (context, config) =>
            turnLoop(context, config, streamFn: provider().call),
        tools: const <AgentTool<dynamic, dynamic>>[],
      ),
      sessionId: sessionId,
      uiStore: store(),
      workerStore: store(),
      telemetry: telemetry,
    );

    await gateway.ask('before start');
    await gateway.start();
    await gateway.close();

    expect(telemetry.spans.map((span) => span.name), [
      'agent.gateway.ask',
      'agent.gateway.start',
      'agent.gateway.close',
    ]);
    expect(telemetry.spans.first.status, 'error');
    expect(
      telemetry.spans.skip(1).every((span) => span.status == 'ok'),
      isTrue,
    );
  });

  test('U6 a provider failure is absorbed by the loop, not thrown', () async {
    AgentXray.attach(sessionId: sessionId);
    final gateway = AgentGateway(
      agent: Agent(
        streamFn: (context, config) => turnLoop(
          context,
          config,
          streamFn: MockPiProvider(
            turns: const <MockTurn>[],
            policy: const FailingScenario.fromTrusted(
              message: 'cassette missing',
            ),
          ).call,
        ),
        tools: const <AgentTool<dynamic, dynamic>>[],
      ),
      sessionId: sessionId,
      uiStore: store(),
      workerStore: store(),
    );

    await gateway.start();
    final asked = await gateway.ask('one');
    await gateway.close();

    expect(asked.errorOrNull, isNull);
  });

  test('U44 a failing spawner is a typed start failure', () async {
    final gateway = gatewayWith(provider());

    final started = await gateway.start(
      spawner: (entryPoint, bootstrap) async =>
          throw StateError('spawn failed'),
    );

    expect(started.errorOrNull, isA<AppFailure>());
  });

  test('a host prompt failure is a typed ask failure', () async {
    final gateway = AgentGateway(
      agent: Agent(
        streamFn: (context, config) =>
            turnLoop(context, config, streamFn: provider().call),
        tools: const <AgentTool<dynamic, dynamic>>[],
      ),
      sessionId: sessionId,
      uiStore: store(),
      workerStore: store(),
      host: _ThrowingHost(),
    );

    final asked = await gateway.ask('one');

    expect(asked.errorOrNull, isA<AppFailure>());
  });

  test('a host close failure does not poison the gateway', () async {
    var spawns = 0;
    final gateway = AgentGateway(
      agent: Agent(
        streamFn: (context, config) =>
            turnLoop(context, config, streamFn: provider().call),
        tools: const <AgentTool<dynamic, dynamic>>[],
      ),
      sessionId: sessionId,
      uiStore: store(),
      workerStore: store(),
      host: _ThrowingHost(),
    );

    await expectLater(gateway.close(), throwsStateError);

    // The failed close released the host: ask reports a fresh gateway, and a
    // later start spawns a new host instead of short-circuiting on the dead one.
    final asked = await gateway.ask('one');
    expect(asked.errorOrNull?.message, contains('not started'));

    final started = await gateway.start(
      spawner: (entryPoint, bootstrap) async {
        spawns++;
        entryPoint(bootstrap);
        return null;
      },
    );

    expect(started.errorOrNull, isNull);
    expect(spawns, 1);
  });

  test('a host close failure ends the span error and rethrows', () async {
    final telemetry = Telemetry();
    final gateway = AgentGateway(
      agent: Agent(
        streamFn: (context, config) =>
            turnLoop(context, config, streamFn: provider().call),
        tools: const <AgentTool<dynamic, dynamic>>[],
      ),
      sessionId: sessionId,
      uiStore: store(),
      workerStore: store(),
      telemetry: telemetry,
      host: _ThrowingHost(),
    );

    await expectLater(gateway.close(), throwsStateError);
    expect(telemetry.spans.single.status, 'error');
  });
}
