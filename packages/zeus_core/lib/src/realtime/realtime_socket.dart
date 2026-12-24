import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

/// `http://host/v1` + `/ws/stations` → `ws://host/v1/ws/stations`.
Uri wsUrl(String apiBaseUrl, String path) {
  final url = Uri.parse('$apiBaseUrl$path');
  return url.replace(scheme: url.scheme == 'https' ? 'wss' : 'ws');
}

/// Access token for the socket; [rejected] — the one the server just closed
/// with 4401. Null: no token now (signed out, or refresh failed) — retry later.
typedef SocketToken = Future<String?> Function({String? rejected});

/// A realtime channel of the API (`/v1/ws/*`, spec stations-map, ADR-0012):
/// sends `{"type":"auth"}` first, then passes events on. Reconnects with
/// exponential backoff 1 → 30 s; on 4401 asks for a fresh token. [ready]
/// fires on every (re)connect: events sent while offline are not replayed,
/// so listeners reload their state then.
class RealtimeSocket {
  RealtimeSocket({
    required this.url,
    required SocketToken token,
    WebSocketChannel Function(Uri)? connect,
    Duration Function(int attempt)? backoff,
  }) : _token = token,
       _connect = connect ?? WebSocketChannel.connect,
       _backoff = backoff ?? _exponential;

  static const unauthorized = 4401;

  /// Not allowed for good (a foreign session, a wrong role): reconnecting
  /// would not help, the socket stops.
  static const forbidden = 4403;

  final Uri url;
  final SocketToken _token;
  final WebSocketChannel Function(Uri) _connect;
  final Duration Function(int attempt) _backoff;

  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final _ready = StreamController<void>.broadcast();
  final _lost = StreamController<void>.broadcast();

  /// Server messages other than `ready`.
  Stream<Map<String, dynamic>> get events => _events.stream;

  Stream<void> get ready => _ready.stream;

  /// The connection failed or broke with an error (no network, server down);
  /// a close by the server does not count.
  Stream<void> get lost => _lost.stream;

  /// Bumped by start/stop: a loop from an older start ends on its own.
  int _generation = 0;
  WebSocketChannel? _channel;

  /// The channel after `ready`: only then the server reads other messages.
  WebSocketChannel? _authed;
  Completer<void> _stopped = Completer<void>();

  bool get running => !_stopped.isCompleted;

  static Duration _exponential(int attempt) =>
      Duration(seconds: min(30, 1 << min(attempt, 5)));

  void start() {
    if (running && _generation > 0) return;
    _stopped = Completer<void>();
    unawaited(_run(++_generation));
  }

  void stop() {
    _generation++;
    if (!_stopped.isCompleted) _stopped.complete();
    unawaited(_channel?.sink.close());
    _channel = _authed = null;
  }

  /// Client → server (support `typing`); dropped until `ready` — such
  /// messages are hints, not data.
  void send(Map<String, Object?> msg) => _authed?.sink.add(jsonEncode(msg));

  Future<void> dispose() async {
    stop();
    await _events.close();
    await _ready.close();
    await _lost.close();
  }

  Future<void> _run(int generation) async {
    var attempt = 0;
    String? rejected;
    while (generation == _generation) {
      final token = await _token(rejected: rejected);
      rejected = null;
      if (token != null && generation == _generation) {
        _authed = null;
        final channel = _channel = _connect(url);
        try {
          await channel.ready;
          channel.sink.add(jsonEncode({'type': 'auth', 'token': token}));
          await for (final raw in channel.stream) {
            final msg = jsonDecode(raw as String) as Map<String, dynamic>;
            if (msg['type'] == 'ready') {
              attempt = 0;
              _authed = channel;
              _ready.add(null);
            } else {
              _events.add(msg);
            }
          }
          if (channel.closeCode == unauthorized) rejected = token;
          if (channel.closeCode == forbidden) {
            stop();
            return;
          }
        } on Object {
          // Connection failed or dropped: back off and retry.
          if (generation == _generation) _lost.add(null);
        }
      }
      if (generation != _generation) return;
      await Future.any([
        Future<void>.delayed(_backoff(attempt++)),
        _stopped.future,
      ]);
    }
  }
}
