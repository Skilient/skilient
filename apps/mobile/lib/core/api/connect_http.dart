import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/http2.dart' as h2;
import 'package:connectrpc/io.dart' as h1;
// connectrpc's own HTTP/2 library: its connection interface is written in these types.
// ignore: depend_on_referenced_packages
import 'package:http2/http2.dart' as http2;

/// The connection failed before an answer came. [dropped] when it had been open: the call may work on a new one. It
/// carries no address and no detail of the call.
final class ConnectionLost extends SocketException {
  const ConnectionLost({required this.dropped}) : super(dropped ? 'The connection dropped' : 'No connection');

  final bool dropped;
}

/// The HTTP under Connect: HTTP/2 to our hosts, HTTP/1.1 to a server on this computer.
connect.HttpClient connectHttpClient(Uri base, {Duration connectTimeout = const Duration(seconds: 10)}) => reportLostConnections(
  base.isScheme('https') ? h2.createHttpClient(transport: Http2Connections(connectTimeout: connectTimeout)) : h1.createHttpClient(HttpClient()..connectionTimeout = connectTimeout),
);

/// Turns every way a connection fails into [ConnectionLost], and gives up as soon as the call is aborted (Connect's
/// clients only look at the signal once they are connected).
connect.HttpClient reportLostConnections(connect.HttpClient inner) => (request) async {
  try {
    final response = inner(request);
    final aborted = request.signal?.future.then<connect.HttpResponse>((reason) => throw reason);
    final answer = await (aborted == null ? response : Future.any([response, aborted]));
    return connect.HttpResponse(answer.status, answer.header, answer.body.handleError((Object error) => throw _reported(error)), answer.trailer);
  } catch (error) {
    throw _reported(error);
  }
};

Object _reported(Object error) {
  if (error is ConnectionLost) return error;
  final cause = error is connect.ConnectException ? error.cause : error;
  // An abort, or a protocol error, already in Connect's words.
  if (cause == null) return error;
  if (cause is ConnectionLost) return cause;
  return ConnectionLost(dropped: cause is! SocketException && cause is! HandshakeException && cause is! TimeoutException);
}

/// One HTTP/2 connection per host, checked with a ping before it is used again after ten quiet seconds and while calls
/// wait on it, so a connection the phone lost (it changed networks, or slept) is replaced and not waited for.
class Http2Connections implements h2.Http2ClientTransport {
  Http2Connections({this.connectTimeout = const Duration(seconds: 10), h2.Http2ClientTransport Function()? open}) : _open = open ?? _keepAlive {
    _current = _open();
  }

  static h2.Http2ClientTransport _keepAlive() =>
      h2.Http2ClientTransport(pingInterval: const Duration(seconds: 10), pingTimeout: const Duration(seconds: 5), idleConnectionTimeout: const Duration(minutes: 5));

  final Duration connectTimeout;
  final h2.Http2ClientTransport Function() _open;
  late h2.Http2ClientTransport _current;

  @override
  Future<http2.ClientTransportStream> makeRequest(Uri uri, List<http2.Header> headers) async {
    final connections = _current;
    final stream = connections.makeRequest(uri, headers);
    try {
      return await stream.timeout(connectTimeout);
    } on TimeoutException {
      // Everyone would wait on the same stuck attempt: start afresh, and end this request if it ever gets through.
      if (identical(connections, _current)) _current = _open();
      stream.then((s) => s.terminate()).ignore();
      throw const ConnectionLost(dropped: false);
    } on SocketException {
      throw const ConnectionLost(dropped: false);
    } on HandshakeException {
      throw const ConnectionLost(dropped: false);
    }
  }
}
