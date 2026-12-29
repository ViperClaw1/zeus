import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/support/data/support_repository.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';
import 'package:zeus_mobile/features/support/presentation/support_controller.dart';

import 'fake_support.dart';

void main() {
  late FakeSupport server;
  late FakeSupportSocket ws;
  late ProviderContainer c;

  setUp(() {
    server = FakeSupport();
    ws = FakeSupportSocket();
    c = ProviderContainer(
      overrides: [
        supportRepositoryProvider.overrideWithValue(server),
        ws.override,
      ],
    );
    addTearDown(c.dispose);
  });

  /// Builds the chat against the server as the test set it up.
  Future<SupportChat> load() {
    c.listen(supportChatProvider, (_, _) {});
    return c.read(supportChatProvider.future);
  }

  SupportChat chat() => c.read(supportChatProvider).requireValue;
  SupportController ctl() => c.read(supportChatProvider.notifier);

  test(
    'no open ticket → the start; a topic opens one and sends its name',
    () async {
      await load();
      expect(chat().ticket, isNull);
      await ctl().chooseTopic(SupportTopic.charging, 'Не начинается зарядка');
      expect(server.openedWith, SupportTopic.charging);
      expect(chat().ticket?.id, 't1');
      expect(chat().messages.single.text, 'Не начинается зарядка');
      expect(chat().messages.single.delivery, Delivery.sent);
      expect(chat().queued, isTrue);
    },
  );

  test('open ticket → its messages; a closed one → the start', () async {
    server
      ..current = const SupportTicket(id: 't1', closed: false, rating: null)
      ..operator('Здравствуйте');
    expect((await load()).messages, hasLength(1));
    expect(chat().queued, isFalse);

    server.current = const SupportTicket(id: 't1', closed: true, rating: null);
    c.invalidate(supportChatProvider);
    expect((await load()).ticket, isNull);
  });

  test(
    'server error → not sent; retry keeps the clientId, one message',
    () async {
      await load();
      server.sendFailure = const ValidationFailure();
      await ctl().send(text: 'Станция 124');
      final failed = chat().messages.single;
      expect(failed.delivery, Delivery.failed);
      expect(failed.offline, isFalse);

      server.sendFailure = null;
      await ctl().retry(failed.clientId!);
      expect(server.sends, [failed.clientId, failed.clientId]);
      expect(chat().messages.single.delivery, Delivery.sent);
    },
  );

  test(
    'no network → offline; the socket back sends it again on its own',
    () async {
      await load();
      server.sendFailure = const NetworkFailure();
      await ctl().send(text: 'Алло');
      expect(chat().offline, isTrue);

      server.sendFailure = null;
      await pumpEventQueue();
      ws.channels.last.send({'type': 'ready'});
      await pumpEventQueue();
      expect(chat().offline, isFalse);
      expect(chat().messages.single.delivery, Delivery.sent);
      expect(server.sends.toSet(), hasLength(1));
    },
  );

  test(
    'socket: operator message, typing, own echo is not doubled, ticket.updated',
    () async {
      server.current = const SupportTicket(
        id: 't1',
        closed: false,
        rating: null,
      );
      await load();
      await ctl().send(text: 'Привет');
      await pumpEventQueue();
      final channel = ws.channels.last..send({'type': 'ready'});
      final own = server.stored.first;
      channel
        ..send({'type': 'typing', 'author': 'operator'})
        ..send({
          'type': 'message.created',
          'message': {
            'id': own.id,
            'clientId': own.clientId,
            'author': 'user',
            'text': own.text,
            'hasPhoto': false,
            'createdAt': '2026-12-22T04:41:00Z',
          },
        });
      await pumpEventQueue();
      expect(chat().typing, isTrue);
      expect(chat().messages, hasLength(1));

      channel.send({
        'type': 'message.created',
        'message': {
          'id': 'op9',
          'author': 'operator',
          'text': 'Проверяем',
          'hasPhoto': false,
          'createdAt': '2026-12-22T04:42:00Z',
        },
      });
      await pumpEventQueue();
      expect(chat().typing, isFalse);
      expect(chat().messages.first.text, 'Проверяем');

      channel.send({
        'type': 'ticket.updated',
        'ticket': {
          'id': 't1',
          'status': 'closed',
          'topic': 'other',
          'createdAt': '2026-12-22T04:40:00Z',
          'closedAt': '2026-12-22T04:46:00Z',
          'lastMessageAt': '2026-12-22T04:46:00Z',
          'rating': null,
          'sessionId': null,
        },
      });
      await pumpEventQueue();
      expect(chat().ticket!.closed, isTrue);
    },
  );

  test(
    'edit and delete: the answer and message.updated replace it in place',
    () async {
      server.current = const SupportTicket(
        id: 't1',
        closed: false,
        rating: null,
      );
      await load();
      await ctl().send(text: 'Станция 12');
      final id = chat().messages.single.id;
      await ctl().edit(id, 'Станция 21');
      expect(chat().messages.single.text, 'Станция 21');
      expect(chat().messages.single.edited, isTrue);

      await pumpEventQueue();
      ws.channels.last.send({
        'type': 'message.updated',
        'message': {
          'id': id,
          'clientId': chat().messages.single.clientId,
          'author': 'user',
          'text': null,
          'hasPhoto': false,
          'createdAt': '2026-12-22T04:41:00Z',
          'editedAt': '2026-12-22T04:42:00Z',
          'deletedAt': '2026-12-22T04:43:00Z',
        },
      });
      await pumpEventQueue();
      expect(chat().messages.single.deleted, isTrue);
      expect(chat().messages.single.text, isNull);

      await ctl().delete(id);
      expect(chat().messages, hasLength(1));
    },
  );

  test('typing is sent at most once per 3 s, after ready', () async {
    server.current = const SupportTicket(id: 't1', closed: false, rating: null);
    await load();
    await pumpEventQueue();
    ws.channels.last.send({'type': 'ready'});
    await pumpEventQueue();
    ctl()
      ..typing()
      ..typing();
    expect(
      ws.channels.last.sent.where((m) => m['type'] == 'typing'),
      hasLength(1),
    );
  });

  test('close, rate, a new question', () async {
    server.current = const SupportTicket(id: 't1', closed: false, rating: null);
    await load();
    await ctl().close();
    expect(chat().ticket!.closed, isTrue);
    await ctl().rate(5);
    expect(chat().ticket!.rating, 5);
    ctl().newQuestion();
    expect(chat().ticket, isNull);
    expect(chat().messages, isEmpty);
  });
}
