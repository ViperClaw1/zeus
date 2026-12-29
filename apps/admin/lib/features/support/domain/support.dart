import 'dart:typed_data';

import 'package:zeus_core/zeus_core.dart';

enum SupportTopic { charging, payment, other }

enum MessageAuthor { user, operator, system }

/// Where an operator's message is: on the server, on its way, or not sent.
enum Delivery { sent, sending, failed }

/// The list's status chips; null — all.
enum TicketStatus { open, closed }

/// OpenAPI `AdminSupportTicket`: the ticket with its author.
class AdminTicket {
  const AdminTicket({
    required this.id,
    required this.closed,
    required this.topic,
    required this.createdAt,
    required this.userId,
    required this.phone,
    required this.role,
    this.name,
    this.subject,
    this.sessionId,
    this.closedAt,
    this.lastMessageAt,
    this.rating,
  });

  final String id;
  final bool closed;
  final SupportTopic topic;
  final DateTime createdAt;
  final String userId;
  final String phone;
  final String? name;
  final Role role;

  /// The start of the first text; null — only photos so far.
  final String? subject;
  final String? sessionId;
  final DateTime? closedAt;
  final DateTime? lastMessageAt;
  final int? rating;

  String get author => name ?? formatPhone(phone);

  /// «#3f2a91»: what the operator says on the phone.
  String get number => '#${id.substring(0, 6)}';

  DateTime get activeAt => lastMessageAt ?? createdAt;

  /// The socket and `close` answer the plain ticket: the author stays.
  AdminTicket withState({
    required bool closed,
    DateTime? closedAt,
    DateTime? lastMessageAt,
    int? rating,
  }) => AdminTicket(
    id: id,
    closed: closed,
    topic: topic,
    createdAt: createdAt,
    userId: userId,
    phone: phone,
    name: name,
    role: role,
    subject: subject,
    sessionId: sessionId,
    closedAt: closedAt,
    lastMessageAt: lastMessageAt,
    rating: rating,
  );
}

typedef TicketsPage = ({List<AdminTicket> items, String? nextCursor});

/// OpenAPI `AdminSupportSummary`.
typedef SupportSummary = ({int open, int closed, num? rating, int rated});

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

  /// The user changed or deleted it (spec support-chat); deleted — no text, no photo.
  final bool edited;
  final bool deleted;

  SupportMessage withDelivery(Delivery d) => SupportMessage(
    id: id,
    clientId: clientId,
    author: author,
    text: text,
    localPhoto: localPhoto,
    createdAt: createdAt,
    delivery: d,
  );
}

/// [list] newest first with [m] in place of the same server id or the same
/// `clientId` (the optimistic copy), else on top: the socket echo and the
/// REST answer of one message meet here.
List<SupportMessage> upsert(List<SupportMessage> list, SupportMessage m) {
  bool same(SupportMessage x) =>
      x.id == m.id || (m.clientId != null && x.clientId == m.clientId);
  final i = list.indexWhere(same);
  if (i < 0) return [m, ...list];
  return [...list]..[i] = m;
}

/// A fresh server page with what only this browser has (not yet sent).
List<SupportMessage> mergePage(
  List<SupportMessage> page,
  List<SupportMessage> current,
) => current
    .where((m) => m.delivery != Delivery.sent)
    .fold(
      page,
      (list, m) =>
          list.any((x) => x.clientId == m.clientId) ? list : [m, ...list],
    );

/// The opened conversation: messages newest first, whether the user types.
class AdminChat {
  const AdminChat({
    required this.ticket,
    this.messages = const [],
    this.typing = false,
  });

  final AdminTicket ticket;
  final List<SupportMessage> messages;
  final bool typing;

  AdminChat copyWith({
    AdminTicket? ticket,
    List<SupportMessage>? messages,
    bool? typing,
  }) => AdminChat(
    ticket: ticket ?? this.ticket,
    messages: messages ?? this.messages,
    typing: typing ?? this.typing,
  );
}
