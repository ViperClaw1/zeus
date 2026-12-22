import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/support/data/support_repository.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/features/support/presentation/support_chat_controller.dart';
import 'package:zeus_core/zeus_core.dart';

import 'fake_support.dart';

void main() {
  late FakeSupport server;
  late FakeSupportSocket ws;
  late ProviderContainer c;
  final id = aTicket().id;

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

  Future<AdminChat> load() {
    c.listen(supportChatProvider(id), (_, _) {});
    return c.read(supportChatProvider(id).future);
  }

  AdminChat chat() => c.read(supportChatProvider(id)).requireValue;
  SupportChatController ctl() => c.read(supportChatProvider(id).notifier);

  test("opens with the messages; an answer is the operator's", () async {
    server.user('Шлагбаум не открывается');
    await load();
    expect(chat().ticket.author, 'Нурлан Бакиров');
    await ctl().send(text: 'Открываю');
    expect(chat().messages.map((m) => (m.author, m.delivery)), [
      (MessageAuthor.operator, Delivery.sent),
      (MessageAuthor.user, Delivery.sent),
    ]);
  });

  test(
    'failed send keeps the message; the retry uses the same clientId',
    () async {
      await load();
      server.sendFailure = const NetworkFailure();
      await ctl().send(text: 'Открываю');
      final failed = chat().messages.single;
      expect(failed.delivery, Delivery.failed);
      server.sendFailure = null;
      await ctl().retry(failed.clientId!);
      expect(chat().messages.single.delivery, Delivery.sent);
      expect(server.calls.where((x) => x.startsWith('send')).toSet(), {
        'send ${failed.clientId}',
      });
      expect(server.stored, hasLength(1));
    },
  );

  test(
    "WS: the user's message and typing arrive; the echo of ours does not double",
    () async {
      await load();
      ws.channels.last.send({'type': 'ready'});
      await pumpEventQueue();
      ws.channels.last.send({'type': 'typing', 'author': 'user'});
      await pumpEventQueue();
      expect(chat().typing, isTrue);
      ws.channels.last.send({
        'type': 'message.created',
        'message': {
          'id': 'x1',
          'clientId': null,
          'author': 'user',
          'text': 'Спасибо',
          'hasPhoto': false,
          'createdAt': '2026-12-22T10:00:00Z',
        },
      });
      await pumpEventQueue();
      expect(chat().typing, isFalse);
      await ctl().send(text: 'Пожалуйста');
      final mine = chat().messages.first;
      ws.channels.last.send({
        'type': 'message.created',
        'message': {
          'id': mine.id,
          'clientId': mine.clientId,
          'author': 'operator',
          'text': 'Пожалуйста',
          'hasPhoto': false,
          'createdAt': '2026-12-22T10:01:00Z',
        },
      });
      await pumpEventQueue();
      expect(chat().messages.map((m) => m.text), ['Пожалуйста', 'Спасибо']);
    },
  );

  test('typing goes to the socket at most once per 3 s', () async {
    await load();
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

  test(
    'close: the ticket keeps its author, the socket update closes it too',
    () async {
      await load();
      await ctl().close();
      expect(chat().ticket.closed, isTrue);
      expect(chat().ticket.author, 'Нурлан Бакиров');
      expect(server.calls, contains('close $id'));
    },
  );
}
