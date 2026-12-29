import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/support_socket.dart';
import 'package:zeus_admin/features/support/data/support_repository.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/features/support/presentation/support_controller.dart';
import 'package:zeus_core/zeus_core.dart';

/// «печатает» shown this long after the last hint; ours sent at most this often.
const typingShown = Duration(seconds: 5);
const typingEvery = Duration(seconds: 3);

final AutoDisposeAsyncNotifierProviderFamily<
  SupportChatController,
  AdminChat,
  String
>
supportChatProvider = AsyncNotifierProvider.autoDispose
    .family<SupportChatController, AdminChat, String>(
      SupportChatController.new,
    );

/// One conversation (spec support-chat): optimistic send with `clientId`,
/// live messages and «печатает» over WS, a fresh page after a reconnect.
class SupportChatController
    extends AutoDisposeFamilyAsyncNotifier<AdminChat, String> {
  final _subs = <StreamSubscription<Object?>>[];
  ProviderSubscription<RealtimeSocket?>? _socket;
  Timer? _typingOff;
  DateTime? _typedAt;

  SupportRepository get _repo => ref.read(supportRepositoryProvider);
  AdminChat get _chat => state.requireValue;
  void _set(AdminChat chat) => state = AsyncData(chat);

  @override
  Future<AdminChat> build(String ticketId) async {
    ref.onDispose(_disconnect);
    final ticket = await _repo.ticket(ticketId);
    final messages = await _repo.messages(ticketId);
    _connect();
    return AdminChat(ticket: ticket, messages: messages);
  }

  Future<void> send({String? text, PickedFile? photo}) {
    final id = uuidV4();
    final m = SupportMessage(
      id: id,
      clientId: id,
      author: MessageAuthor.operator,
      text: text,
      localPhoto: photo?.bytes,
      createdAt: almatyTime(DateTime.now()),
      delivery: Delivery.sending,
    );
    _set(_chat.copyWith(messages: upsert(_chat.messages, m)));
    return _deliver(m, photo);
  }

  /// «Повторить»: the same `clientId`, so the server never doubles it.
  Future<void> retry(String clientId) {
    final m = _chat.messages.firstWhere((x) => x.clientId == clientId);
    _set(
      _chat.copyWith(
        messages: upsert(_chat.messages, m.withDelivery(Delivery.sending)),
      ),
    );
    final bytes = m.localPhoto;
    return _deliver(
      m,
      bytes == null ? null : (name: 'photo.jpg', bytes: bytes),
    );
  }

  Future<void> _deliver(SupportMessage m, PickedFile? photo) async {
    try {
      final sent = await _repo.send(
        _chat.ticket.id,
        clientId: m.clientId!,
        text: m.text,
        photo: photo,
      );
      _set(_chat.copyWith(messages: upsert(_chat.messages, sent)));
    } on AppFailure {
      final failed = m.withDelivery(Delivery.failed);
      _set(_chat.copyWith(messages: upsert(_chat.messages, failed)));
    }
  }

  /// «Закрыть обращение». Throws [AppFailure].
  Future<void> close() async {
    _set(_chat.copyWith(ticket: await _repo.close(_chat.ticket)));
    ref
      ..invalidate(supportTicketsProvider)
      ..invalidate(supportSummaryProvider);
  }

  /// Called on input; the user hears at most one per [typingEvery].
  void typing() {
    final now = DateTime.now();
    if (_typedAt != null && now.difference(_typedAt!) < typingEvery) return;
    _typedAt = now;
    _socket?.read()?.send({'type': 'typing'});
  }

  void _connect() {
    final sub = _socket = ref.listen(supportSocketProvider(arg), (_, _) {});
    final socket = sub.read();
    if (socket == null) return;
    _subs
      ..add(socket.events.listen(_onEvent))
      ..add(socket.ready.listen((_) => unawaited(_resync())));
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
        final typing = chat.typing && m.author != MessageAuthor.user;
        _set(chat.copyWith(messages: upsert(chat.messages, m), typing: typing));
      case 'message.updated':
        final m = messageFromJson(e['message'] as Map<String, dynamic>);
        _set(chat.copyWith(messages: upsert(chat.messages, m)));
      case 'typing' when e['author'] == 'user':
        _typingOff?.cancel();
        _typingOff = Timer(
          typingShown,
          () => _set(_chat.copyWith(typing: false)),
        );
        _set(chat.copyWith(typing: true));
      case 'ticket.updated':
        _set(
          chat.copyWith(
            ticket: ticketFromJson(
              chat.ticket,
              e['ticket'] as Map<String, dynamic>,
            ),
          ),
        );
    }
  }

  /// After (re)connecting: events missed without the socket are not resent.
  Future<void> _resync() async {
    try {
      final ticket = await _repo.ticket(arg);
      final page = await _repo.messages(arg);
      _set(
        AdminChat(
          ticket: ticket,
          messages: mergePage(page, _chat.messages),
          typing: _chat.typing,
        ),
      );
    } on AppFailure {
      return; // the next ready tries again
    }
  }
}
