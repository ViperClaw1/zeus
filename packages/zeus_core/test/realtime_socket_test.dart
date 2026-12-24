import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  late List<FakeChannel> channels;
  late List<String?> asked;
  late RealtimeSocket socket;

  setUp(() {
    channels = [];
    asked = [];
    var issued = 0;
    socket = RealtimeSocket(
      url: Uri.parse('ws://test/v1/ws/stations'),
      token: ({rejected}) async {
        asked.add(rejected);
        return 't${++issued}';
      },
      connect: (_) {
        final c = FakeChannel();
        channels.add(c);
        return c;
      },
      backoff: (_) => Duration.zero,
    );
  });

  tearDown(() => socket.dispose());

  test('wsUrl: http → ws, https → wss, keeps /v1', () {
    expect(
      wsUrl('http://10.0.2.2:3000/v1', '/ws/stations').toString(),
      'ws://10.0.2.2:3000/v1/ws/stations',
    );
    expect(
      wsUrl('https://zeus.kz/api/v1', '/ws/stations').toString(),
      'wss://zeus.kz/api/v1/ws/stations',
    );
  });

  group('RealtimeSocket', () {
    test('auth first; ready and events go to listeners', () async {
      final ready = <void>[];
      final events = <Map<String, dynamic>>[];
      socket.ready.listen(ready.add);
      socket.events.listen(events.add);
      socket.start();
      await pumpEventQueue();
      expect(channels.single.sent, [
        {'type': 'auth', 'token': 't1'},
      ]);
      channels.single
        ..send({'type': 'ready'})
        ..send({'type': 'station.status', 'station': <String, dynamic>{}});
      await pumpEventQueue();
      expect(ready, hasLength(1));
      expect(events.single['type'], 'station.status');
    });

    test('lost: on an error, not on a close by the server', () async {
      var lost = 0;
      socket.lost.listen((_) => lost++);
      socket.start();
      await pumpEventQueue();
      await channels.first.close();
      await pumpEventQueue();
      expect(lost, 0);
      await channels.last.fail();
      await pumpEventQueue();
      expect(lost, 1);
      expect(channels, hasLength(3));
    });

    test('send: dropped before ready, delivered after', () async {
      socket.start();
      await pumpEventQueue();
      socket.send({'type': 'typing'});
      channels.single.send({'type': 'ready'});
      await pumpEventQueue();
      socket.send({'type': 'typing'});
      expect(channels.single.sent, [
        {'type': 'auth', 'token': 't1'},
        {'type': 'typing'},
      ]);
    });

    test('4401 → fresh token for the rejected one, reconnect', () async {
      socket.start();
      await pumpEventQueue();
      await channels.first.close(RealtimeSocket.unauthorized);
      await pumpEventQueue();
      expect(asked, [null, 't1']);
      expect(channels, hasLength(2));
      expect(channels.last.sent.single['token'], 't2');
    });

    test('4403 → stops, no reconnect', () async {
      socket.start();
      await pumpEventQueue();
      await channels.single.close(RealtimeSocket.forbidden);
      await pumpEventQueue();
      expect(channels, hasLength(1));
      expect(socket.running, isFalse);
    });

    test('drop → reconnect and ready again; stop ends it', () async {
      final ready = <void>[];
      socket.ready.listen(ready.add);
      socket.start();
      await pumpEventQueue();
      channels.first.send({'type': 'ready'});
      await pumpEventQueue();
      await channels.first.close(1006);
      await pumpEventQueue();
      channels.last.send({'type': 'ready'});
      await pumpEventQueue();
      expect(ready, hasLength(2));

      socket.stop();
      await pumpEventQueue();
      expect(channels, hasLength(2));
    });
  });
}
