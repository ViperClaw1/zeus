import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  final zeus = ref.watch(zeusApiProvider);
  return SupportRepository(zeus.getAdminApi(), zeus.getSupportApi());
});

/// A message photo: private, only through the API with the token.
final AutoDisposeFutureProviderFamily<Uint8List, (String, String)>
supportPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List, (String, String)>(
      (ref, ids) => ref.watch(supportRepositoryProvider).photo(ids.$1, ids.$2),
    );

/// The operator's side of spec support-chat: `/admin/support/*` for the list,
/// the shared `/support/tickets/*` for the conversation. Errors leave as
/// [AppFailure].
class SupportRepository {
  SupportRepository(this._admin, this._support);

  final api.AdminApi _admin;
  final api.SupportApi _support;

  /// [q] — a part of the author's phone or name.
  Future<TicketsPage> list({
    TicketStatus? status,
    String q = '',
    String? cursor,
  }) => _guard(() async {
    final p = (await _admin.listAdminSupportTickets(
      status: status?.name,
      q: q.isEmpty ? null : q,
      cursor: cursor,
    )).data!;
    return (items: p.items.map(_ticket).toList(), nextCursor: p.nextCursor);
  });

  Future<AdminTicket> ticket(String id) => _guard(
    () async =>
        _ticket((await _admin.getAdminSupportTicket(ticketId: id)).data!),
  );

  Future<SupportSummary> summary() => _guard(() async {
    final s = (await _admin.getAdminSupportSummary()).data!;
    return (open: s.open, closed: s.closed, rating: s.rating, rated: s.rated);
  });

  /// The latest 50, newest first.
  Future<List<SupportMessage>> messages(String ticketId) => _guard(() async {
    final page = (await _support.listSupportMessages(ticketId: ticketId)).data!;
    return page.items.map(messageFromApi).toList();
  });

  /// The same [clientId] again returns the first message: retries are safe.
  Future<SupportMessage> send(
    String ticketId, {
    required String clientId,
    String? text,
    PickedFile? photo,
  }) => _guard(() async {
    final r = await _support.sendSupportMessage(
      ticketId: ticketId,
      clientId: clientId,
      text: text,
      photo: photo == null
          ? null
          : MultipartFile.fromBytes(photo.bytes, filename: photo.name),
    );
    return messageFromApi(r.data!);
  });

  Future<Uint8List> photo(String ticketId, String messageId) => _guard(
    () async => (await _support.getSupportMessagePhoto(
      ticketId: ticketId,
      messageId: messageId,
    )).data!,
  );

  /// The new state of [ticket]; the author is kept.
  Future<AdminTicket> close(AdminTicket ticket) => _guard(() async {
    final t = (await _support.closeSupportTicket(ticketId: ticket.id)).data!;
    return withState(ticket, t);
  });
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw AppFailure.from(e);
  }
}

AdminTicket _ticket(api.AdminSupportTicket t) => AdminTicket(
  id: t.id,
  closed: t.status == api.AdminSupportTicketStatusEnum.closed,
  topic: SupportTopic.values.byName(t.topic.name),
  createdAt: almatyTime(t.createdAt),
  userId: t.user.id,
  phone: t.user.phone,
  name: t.user.name,
  role: Role.values.byName(t.user.role.name),
  subject: t.subject,
  sessionId: t.sessionId,
  closedAt: _time(t.closedAt),
  lastMessageAt: _time(t.lastMessageAt),
  rating: t.rating,
);

DateTime? _time(DateTime? t) => t == null ? null : almatyTime(t);

/// [ticket] with the state of a plain `SupportTicket` (REST or socket).
AdminTicket withState(AdminTicket ticket, api.SupportTicket t) =>
    ticket.withState(
      closed: t.status == api.SupportTicketStatusEnum.closed,
      closedAt: _time(t.closedAt),
      lastMessageAt: _time(t.lastMessageAt),
      rating: t.rating,
    );

/// Socket payloads have the REST shapes (spec support-chat).
SupportMessage messageFromJson(Map<String, dynamic> json) =>
    messageFromApi(api.SupportMessage.fromJson(json));

AdminTicket ticketFromJson(AdminTicket ticket, Map<String, dynamic> json) =>
    withState(ticket, api.SupportTicket.fromJson(json));

SupportMessage messageFromApi(api.SupportMessage m) => SupportMessage(
  id: m.id,
  clientId: m.clientId,
  // `.value`: the generated name of `operator` is `operator_`.
  author: MessageAuthor.values.byName(m.author.value),
  text: m.text,
  hasPhoto: m.hasPhoto,
  createdAt: almatyTime(m.createdAt),
  edited: m.editedAt != null,
  deleted: m.deletedAt != null,
);
