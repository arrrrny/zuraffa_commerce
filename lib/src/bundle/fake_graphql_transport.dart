import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// Offline [GraphqlTransport] for mock-first mode.
///
/// Every send answers the scripted [response] - a typed [Err] when none is
/// scripted - and no socket is ever opened. [close] is idempotent.
final class FakeGraphqlTransport implements GraphqlTransport {
  FakeGraphqlTransport({this.response});

  /// The scripted answer for every request.
  final Result<GraphqlWireResponse, AppFailure>? response;

  /// How many requests were sent (proof that a request reached the transport).
  int sends = 0;

  bool _closed = false;

  /// Whether [close] already ran.
  bool get isClosed => _closed;

  @override
  Future<Result<GraphqlWireResponse, AppFailure>> send(
    GraphqlRequest request, {
    required ZfaContext context,
  }) async {
    sends++;
    return response ??
        Err<GraphqlWireResponse, AppFailure>(
          AppFailure.unexpected(
            message: 'FakeGraphqlTransport has no scripted response',
          ),
        );
  }

  @override
  Stream<Result<GraphqlWireResponse, AppFailure>> subscribe(
    GraphqlRequest request, {
    required ZfaContext context,
  }) async* {
    yield await send(request, context: context);
  }

  @override
  Future<void> close() async {
    _closed = true;
  }
}
