/// Test helpers for packages that use zeus_core; not for app code.
library;

import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// Test double for [WebSocketChannel]: the server side of one connection —
/// what the app sent, what to send it. Pass it via `RealtimeSocket.connect`.
class FakeChannel implements WebSocketChannel {
  final _server = StreamController<dynamic>();
  final sent = <Map<String, dynamic>>[];

  @override
  int? closeCode;

  @override
  Future<void> get ready async {}

  @override
  Stream<dynamic> get stream => _server.stream;

  @override
  late final WebSocketSink sink = _Sink(this);

  void send(Map<String, dynamic> msg) => _server.add(jsonEncode(msg));

  /// The connection breaks with an error, as without network.
  Future<void> fail() async {
    _server.addError(Exception('connection lost'));
    await close();
  }

  Future<void> close([int? code]) async {
    closeCode = code;
    if (!_server.isClosed) await _server.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sink implements WebSocketSink {
  _Sink(this._channel);

  final FakeChannel _channel;

  @override
  void add(dynamic data) =>
      _channel.sent.add(jsonDecode(data as String) as Map<String, dynamic>);

  @override
  Future<void> close([int? closeCode, String? closeReason]) =>
      _channel.close(closeCode);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
