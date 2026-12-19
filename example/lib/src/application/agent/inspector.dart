import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// Reads the agent's tool-call log for the X-Ray inspector.
final class AgentInspector {
  AgentInspector({required this.toolCalls, this.telemetry});

  final ZfaStoreAdapter<ToolCall> toolCalls;
  final Telemetry? telemetry;

  /// One line per tool call: `toolName state arguments -> outcome`.
  Future<Result<List<String>, AppFailure>> entries() =>
      tracedResult(telemetry, 'agent.inspector.entries', () async {
        final all = await toolCalls.readAll();
        switch (all) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            return Ok(<String>[
              for (final call in value)
                '${call.toolName} ${call.state} ${call.argumentsJson} -> '
                    '${call.outcomeJson ?? ''}',
            ]);
        }
      });
}
