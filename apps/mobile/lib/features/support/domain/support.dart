import 'dart:typed_data';

enum SupportTopic { charging, payment, other }

enum MessageAuthor { user, operator, system }

/// Where an own message is: on the server, on its way, or not sent.
enum Delivery { sent, sending, failed }

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.closed,
    required this.rating,
    this.closedAt,
  });

  final String id;
  final bool closed;
  final DateTime? closedAt;
  final int? rating;
}

class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.author,
    required this.createdAt,
    this.clientId,
    this.text,
    this.hasPhoto = false,
    this.localPhoto,
    this.delivery = Delivery.sent,
    this.offline = false,
    this.edited = false,
    this.deleted = false,
  });

  /// Server id; `clientId` until the server answers.
  final String id;
  final String? clientId;
  final MessageAuthor author;
  final String? text;
  final bool hasPhoto;

  /// The picked photo while it is not on the server (and to retry it).
  final Uint8List? localPhoto;
  final DateTime createdAt;
  final Delivery delivery;

  /// Failed for lack of network: sent again on its own once the socket is back.
  final bool offline;

  /// «изменено» by the time; deleted — «Сообщение удалено», no text or photo.
  final bool edited;
  final bool deleted;

  SupportMessage failed({required bool offline}) => SupportMessage(
    id: id,
    clientId: clientId,
    author: author,
    text: text,
    localPhoto: localPhoto,
    createdAt: createdAt,
    delivery: Delivery.failed,
    offline: offline,
  );

  SupportMessage sending() => SupportMessage(
    id: id,
    clientId: clientId,
    author: author,
    text: text,
    localPhoto: localPhoto,
    createdAt: createdAt,
    delivery: Delivery.sending,
  );
}

/// [list] newest first with [m] in place of the same server id or the same
/// `clientId` (the optimistic copy), else on top. A socket echo and the REST
/// answer of the same message meet here.
List<SupportMessage> upsert(List<SupportMessage> list, SupportMessage m) {
  bool same(SupportMessage x) =>
      x.id == m.id || (m.clientId != null && x.clientId == m.clientId);
  final i = list.indexWhere(same);
  if (i < 0) return [m, ...list];
  return [...list]..[i] = m;
}

/// A fresh server page merged with what only this device has (not yet sent).
List<SupportMessage> mergePage(
  List<SupportMessage> page,
  List<SupportMessage> current,
) {
  final local = current.where((m) => m.delivery != Delivery.sent);
  return local.fold(page, (list, m) {
    final known = list.any((x) => x.clientId == m.clientId);
    return known ? list : [m, ...list];
  });
}

/// The chat: the current ticket (null — start, «С чем нужна помощь?»), its
/// messages newest first, and whether the operator is typing.
class SupportChat {
  const SupportChat({
    this.ticket,
    this.messages = const [],
    this.typing = false,
  });

  final SupportTicket? ticket;
  final List<SupportMessage> messages;
  final bool typing;

  /// «Вы в очереди»: open, no operator has answered yet.
  bool get queued =>
      ticket != null &&
      !ticket!.closed &&
      !messages.any((m) => m.author == MessageAuthor.operator);

  /// «Нет подключения»: something waits for the network.
  bool get offline => messages.any((m) => m.offline);

  SupportChat copyWith({
    SupportTicket? ticket,
    List<SupportMessage>? messages,
    bool? typing,
  }) => SupportChat(
    ticket: ticket ?? this.ticket,
    messages: messages ?? this.messages,
    typing: typing ?? this.typing,
  );
}
