import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/support_socket.dart';
import 'package:zeus_mobile/features/support/data/support_repository.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';

/// Typing hints: «печатает» shown this long after the last one, sent at most this often.
const typingShown = Duration(seconds: 5);
const typingEvery = Duration(seconds: 3);

final supportChatProvider =
    AutoDisposeAsyncNotifierProvider<SupportController, SupportChat>(
      SupportController.new,
    );

/// Spec support-chat: optimistic send with `clientId` (a retry never doubles),
/// live updates over WS, after a reconnect a fresh page and the offline
/// messages sent again.
class SupportController extends AutoDisposeAsyncNotifier<SupportChat> {
  ProviderSubscription<RealtimeSocket?>? _socket;
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _typingOff;
  DateTime? _typedAt;

  SupportRepository get _repo => ref.read(supportRepositoryProvider);

  @override
  Future<SupportChat> build() async {
    ref.onDispose(_disconnect);
    final ticket = await _repo.latest();
    if (ticket == null || ticket.closed) return const SupportChat();
    final messages = await _repo.messages(ticket.id);
    _connect(ticket.id);
    return SupportChat(ticket: ticket, messages: messages);
  }

  SupportChat get _chat => state.requireValue;

  void _set(SupportChat chat) => state = AsyncData(chat);

  /// A topic from the start card: the ticket gets it, its name goes as the first message.
  Future<void> chooseTopic(SupportTopic topic, String label) async {
    if (_chat.ticket == null) {
      try {
        await _openTicket(topic);
      } on AppFailure {
        // The message below shows it as not sent; its retry opens the ticket.
      }
    }
    await send(text: label);
  }

  Future<void> send({String? text, Uint8List? photo}) {
    final id = uuidV4();
    final m = SupportMessage(
      id: id,
      clientId: id,
      author: MessageAuthor.user,
      text: text,
      localPhoto: photo,
      createdAt: DateTime.now(),
      delivery: Delivery.sending,
    );
    _set(_chat.copyWith(messages: upsert(_chat.messages, m)));
    return _deliver(m);
  }

  /// «Повторить отправку»: the same `clientId`.
  Future<void> retry(String clientId) {
    final m = _chat.messages
        .firstWhere((x) => x.clientId == clientId)
        .sending();
    _set(_chat.copyWith(messages: upsert(_chat.messages, m)));
    return _deliver(m);
  }

  Future<void> _deliver(SupportMessage m) async {
    try {
      final ticket = _chat.ticket ?? await _openTicket(SupportTopic.other);
      final sent = await _repo.send(
        ticket.id,
        clientId: m.clientId!,
        text: m.text,
        photo: m.localPhoto,
      );
      _set(_chat.copyWith(messages: upsert(_chat.messages, sent)));
    } on AppFailure catch (e) {
      final failed = m.failed(offline: e is NetworkFailure);
      _set(_chat.copyWith(messages: upsert(_chat.messages, failed)));
    }
  }

  Future<SupportTicket> _openTicket(SupportTopic topic) async {
    final ticket = await _repo.open(topic);
    _set(_chat.copyWith(ticket: ticket));
    _connect(ticket.id);
    return ticket;
  }

  /// New text of an own message. Throws [AppFailure].
  Future<void> edit(String messageId, String text) async {
    final m = await _repo.edit(_chat.ticket!.id, messageId, text);
    _set(_chat.copyWith(messages: upsert(_chat.messages, m)));
  }

  /// «Сообщение удалено» stays in place. Throws [AppFailure].
  Future<void> delete(String messageId) async {
    final m = await _repo.delete(_chat.ticket!.id, messageId);
    _set(_chat.copyWith(messages: upsert(_chat.messages, m)));
  }

  /// «Всё получилось», «Отменить ожидание». Throws [AppFailure].
  Future<void> close() async =>
      _set(_chat.copyWith(ticket: await _repo.close(_chat.ticket!.id)));

  /// Throws [AppFailure].
  Future<void> rate(int rating) async =>
      _set(_chat.copyWith(ticket: await _repo.rate(_chat.ticket!.id, rating)));

  /// «Задать новый вопрос»: back to the start; the next message opens a ticket.
  void newQuestion() {
    _disconnect();
    _set(const SupportChat());
  }

  /// Called on input; the server hears at most one per [typingEvery].
  void typing() {
    final now = DateTime.now();
    if (_typedAt != null && now.difference(_typedAt!) < typingEvery) return;
    _typedAt = now;
    _socket?.read()?.send({'type': 'typing'});
  }

  void _connect(String ticketId) {
    _disconnect();
    final sub = _socket = ref.listen(
      supportSocketProvider(ticketId),
      (_, _) {},
    );
    final socket = sub.read();
    if (socket == null) return;
    _subs
      ..add(socket.events.listen(_onEvent))
      ..add(socket.ready.listen((_) => unawaited(_resync(ticketId))));
    socket.start();
  }

  void _disconnect() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    _socket?.close();
    _socket = null;
    _typingOff?.cancel();
  }

  void _onEvent(Map<String, dynamic> e) {
    final chat = state.valueOrNull;
    if (chat == null) return;
    switch (e['type']) {
      case 'message.created':
        final m = messageFromJson(e['message'] as Map<String, dynamic>);
        final typing = chat.typing && m.author != MessageAuthor.operator;
        _set(chat.copyWith(messages: upsert(chat.messages, m), typing: typing));
      case 'message.updated':
        final m = messageFromJson(e['message'] as Map<String, dynamic>);
        _set(chat.copyWith(messages: upsert(chat.messages, m)));
      case 'typing' when e['author'] == 'operator':
        _typingOff?.cancel();
        _typingOff = Timer(
          typingShown,
          () => _set(_chat.copyWith(typing: false)),
        );
        _set(chat.copyWith(typing: true));
      case 'ticket.updated':
        _set(
          chat.copyWith(
            ticket: ticketFromJson(e['ticket'] as Map<String, dynamic>),
          ),
        );
    }
  }

  /// After (re)connecting: events missed without the socket are not resent.
  Future<void> _resync(String ticketId) async {
    try {
      final ticket = await _repo.ticket(ticketId);
      final page = await _repo.messages(ticketId);
      _set(
        _chat.copyWith(
          ticket: ticket,
          messages: mergePage(page, _chat.messages),
        ),
      );
    } on AppFailure {
      return; // the next ready tries again
    }
    final waiting = _chat.messages.where((m) => m.offline).toList();
    for (final m in waiting.reversed) {
      await retry(m.clientId!);
    }
  }
}
