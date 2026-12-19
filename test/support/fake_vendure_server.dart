import 'dart:convert';
import 'dart:io';

/// One recorded request to the fake Vendure server.
final class RecordedGraphqlRequest {
  RecordedGraphqlRequest({
    required this.method,
    required this.path,
    required this.headers,
    required this.body,
  });

  final String method;
  final String path;
  final Map<String, String> headers;
  final String body;

  Map<String, Object?> get json => jsonDecode(body) as Map<String, Object?>;
  String? get document => json['query'] as String?;
}

/// A scripted answer for the next request.
final class VendureReply {
  const VendureReply({
    this.status = 200,
    required this.body,
    this.delay = Duration.zero,
    this.headers = const <String, String>{},
  });

  final int status;
  final String body;
  final Duration delay;
  final Map<String, String> headers;
}

/// A local Vendure Shop API stand-in: records requests and plays scripted
/// GraphQL replies, so the real transport is exercised without the network.
final class FakeVendureServer {
  FakeVendureServer._(this._server, this._replies);

  final HttpServer _server;
  final List<VendureReply> _replies;

  /// Every request received, in order.
  final List<RecordedGraphqlRequest> requests = <RecordedGraphqlRequest>[];

  static Future<FakeVendureServer> start({
    List<VendureReply> replies = const <VendureReply>[],
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final fake = FakeVendureServer._(server, List<VendureReply>.of(replies));
    server.listen(fake._handle);
    return fake;
  }

  /// The Shop API endpoint of this server.
  Uri get endpoint => Uri.parse('http://127.0.0.1:${_server.port}/shop-api');

  /// Queues the answer for the next request.
  void enqueue(VendureReply reply) => _replies.add(reply);

  Future<void> _handle(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    final headers = <String, String>{};
    request.headers.forEach((name, values) {
      headers[name.toLowerCase()] = values.join(', ');
    });
    requests.add(
      RecordedGraphqlRequest(
        method: request.method,
        path: request.uri.path,
        headers: headers,
        body: body,
      ),
    );
    final reply = _replies.isEmpty
        ? const VendureReply(body: '{"data":{}}')
        : _replies.removeAt(0);
    if (reply.delay > Duration.zero) {
      await Future<void>.delayed(reply.delay);
    }
    request.response
      ..statusCode = reply.status
      ..headers.contentType = ContentType.json;
    reply.headers.forEach(request.response.headers.set);
    request.response.write(reply.body);
    await request.response.close();
  }

  Future<void> close() => _server.close(force: true);
}
