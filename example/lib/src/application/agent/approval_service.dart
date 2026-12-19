import 'dart:async';
import 'dart:convert';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// The approval state machine for AI-proposed tool calls.
///
/// A call is `proposed` until the user approves or rejects it; approval
/// executes it at most once, after a stock re-check. This is the safety gate
/// between the agent's proposal and any real state change.
///
/// Every operation runs on one FIFO tail, so a double approval cannot pass the
/// `proposed` check twice before either write lands.
final class ToolApprovalService {
  ToolApprovalService({
    required this.toolCalls,
    required this.addToCart,
    required this.stockOf,
    required this.transcript,
    this.telemetry,
  });

  final ZfaStoreAdapter<ToolCall> toolCalls;
  final Future<Result<void, AppFailure>> Function(String sku) addToCart;
  final int Function(String sku) stockOf;
  final void Function(String entry) transcript;
  final Telemetry? telemetry;

  static int _sequence = 0;

  final String _instanceId = DateTime.now().microsecondsSinceEpoch
      .toRadixString(36);
  Future<void> _tail = Future<void>.value();

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  /// Records a proposed call without executing it.
  Future<Result<ToolCall, AppFailure>> propose({
    required String agentSessionId,
    required String toolName,
    required String argumentsJson,
    required ZfaContext context,
  }) => tracedResult(
    telemetry,
    'agent.approval.propose',
    () => _serialized(() async {
      final call = ToolCall.fromTrusted(
        toolCallId: 'call-$_instanceId-${_sequence++}',
        agentSessionId: agentSessionId,
        toolName: toolName,
        argumentsJson: argumentsJson,
        state: 'proposed',
      );
      final written = await toolCalls.upsert(call);
      switch (written) {
        case Err(:final failure):
          return Err(failure);
        case Ok():
      }
      transcript('proposed $toolName $argumentsJson');
      return Ok(call);
    }),
    attributes: <String, String>{'agent.tool': toolName},
  );

  /// Executes a proposed call once, re-checking stock.
  Future<Result<ToolCall, AppFailure>> approve(
    String toolCallId,
    ZfaContext context,
  ) =>
      tracedResult(
        telemetry,
        'agent.approval.approve',
        () => _serialized(() async {
          final read = await toolCalls.read(toolCallId);
          switch (read) {
            case Err(:final failure):
              return Err(failure);
            case Ok(:final value):
              if (value == null) {
                return Err(
                  AppFailure.notFound(message: 'no tool call $toolCallId'),
                );
              }
              if (value.state != 'proposed') {
                return Err(
                  AppFailure.policyDenied(
                    message:
                        'tool call $toolCallId is ${value.state}, not proposed',
                    code: 'agent.call_not_proposed',
                  ),
                );
              }
              final sku = _skuOf(value.argumentsJson);
              if (sku == null) {
                return _fail(
                  value,
                  AppFailure.boundaryViolation(
                    message: 'tool call $toolCallId has no sku argument',
                    violations: const [],
                  ),
                );
              }
              if (stockOf(sku) <= 0) {
                return _fail(
                  value,
                  AppFailure.notFound(
                    message: 'out of stock: $sku',
                    code: 'cart.out_of_stock',
                  ),
                );
              }
              final added = await addToCart(sku);
              switch (added) {
                case Err(:final failure):
                  return _fail(value, failure);
                case Ok():
              }
              final executed = value.copyWith(state: 'executed');
              final persisted = await toolCalls.upsert(executed);
              switch (persisted) {
                case Err(:final failure):
                  return Err(failure);
                case Ok():
              }
              transcript('executed ${value.toolName} $sku');
              return Ok(executed);
          }
        }),
        attributes: <String, String>{'agent.tool_call_id': toolCallId},
      );

  /// Rejects a proposed call; the cart is untouched.
  Future<Result<ToolCall, AppFailure>> reject(
    String toolCallId,
    ZfaContext context,
  ) =>
      tracedResult(
        telemetry,
        'agent.approval.reject',
        () => _serialized(() async {
          final read = await toolCalls.read(toolCallId);
          switch (read) {
            case Err(:final failure):
              return Err(failure);
            case Ok(:final value):
              if (value == null) {
                return Err(
                  AppFailure.notFound(message: 'no tool call $toolCallId'),
                );
              }
              if (value.state != 'proposed') {
                return Err(
                  AppFailure.policyDenied(
                    message:
                        'tool call $toolCallId is ${value.state}, not proposed',
                    code: 'agent.call_not_proposed',
                  ),
                );
              }
              final rejected = value.copyWith(state: 'rejected');
              final persisted = await toolCalls.upsert(rejected);
              switch (persisted) {
                case Err(:final failure):
                  return Err(failure);
                case Ok():
              }
              transcript('rejected ${value.toolName} ${value.toolCallId}');
              return Ok(rejected);
          }
        }),
        attributes: <String, String>{'agent.tool_call_id': toolCallId},
      );

  Future<Result<ToolCall, AppFailure>> _fail(
    ToolCall call,
    AppFailure failure,
  ) async {
    final failed = call.copyWith(
      state: 'failed',
      outcomeJson: jsonEncode(<String, Object?>{'error': failure.message}),
    );
    await toolCalls.upsert(failed);
    transcript('failed ${call.toolCallId}: ${failure.message}');
    return Err(failure);
  }

  String? _skuOf(String argumentsJson) {
    try {
      final decoded = jsonDecode(argumentsJson);
      if (decoded is Map<String, Object?>) {
        final sku = decoded['sku'];
        return sku is String ? sku : null;
      }
    } on Object {
      return null;
    }
    return null;
  }
}
