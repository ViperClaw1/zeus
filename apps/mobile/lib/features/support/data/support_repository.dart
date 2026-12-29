import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => SupportRepository(ref.watch(zeusApiProvider).getSupportApi()),
);

/// A message photo: private, only through the API with the token.
final AutoDisposeFutureProviderFamily<Uint8List, (String, String)>
supportPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List, (String, String)>(
      (ref, ids) => ref.watch(supportRepositoryProvider).photo(ids.$1, ids.$2),
    );

/// Wraps the generated SupportApi (spec support-chat); errors leave as
/// [AppFailure].
class SupportRepository {
  SupportRepository(this._api);

  final api.SupportApi _api;

  /// The newest ticket: the open one if any (the server lists it first).
  Future<SupportTicket?> latest() => _guard(() async {
    final page = (await _api.listSupportTickets()).data!;
    return page.items.isEmpty ? null : ticketFromApi(page.items.first);
  });

  /// The open ticket, a new one if none (a retry returns the same).
  Future<SupportTicket> open(SupportTopic topic) => _guard(() async {
    final input = api.SupportTicketInput(
      topic: api.SupportTopic.values.byName(topic.name),
    );
    return ticketFromApi(
      (await _api.openSupportTicket(supportTicketInput: input)).data!,
    );
  });

  Future<SupportTicket> ticket(String id) => _guard(
    () async =>
        ticketFromApi((await _api.getSupportTicket(ticketId: id)).data!),
  );

  /// The first page (50, newest first): the chat starts from the latest.
  Future<List<SupportMessage>> messages(String ticketId) => _guard(() async {
    final page = (await _api.listSupportMessages(ticketId: ticketId)).data!;
    return page.items.map(messageFromApi).toList();
  });

  /// The same [clientId] again returns the first message: retries are safe.
  Future<SupportMessage> send(
    String ticketId, {
    required String clientId,
    String? text,
    Uint8List? photo,
  }) => _guard(() async {
    final r = await _api.sendSupportMessage(
      ticketId: ticketId,
      clientId: clientId,
      text: text,
      photo: photo == null
          ? null
          : MultipartFile.fromBytes(
              photo,
              filename: 'photo.jpg',
              contentType: DioMediaType('image', 'jpeg'),
            ),
    );
    return messageFromApi(r.data!);
  });

  /// Own text message of an open ticket (spec support-chat).
  Future<SupportMessage> edit(String ticketId, String messageId, String text) =>
      _guard(() async {
        final r = await _api.editSupportMessage(
          ticketId: ticketId,
          messageId: messageId,
          editSupportMessageRequest: api.EditSupportMessageRequest(text: text),
        );
        return messageFromApi(r.data!);
      });

  /// The message stays as «Сообщение удалено»; a repeat answers the same.
  Future<SupportMessage> delete(String ticketId, String messageId) => _guard(
    () async => messageFromApi(
      (await _api.deleteSupportMessage(
        ticketId: ticketId,
        messageId: messageId,
      )).data!,
    ),
  );

  Future<Uint8List> photo(String ticketId, String messageId) => _guard(
    () async => (await _api.getSupportMessagePhoto(
      ticketId: ticketId,
      messageId: messageId,
    )).data!,
  );

  Future<SupportTicket> close(String id) => _guard(
    () async =>
        ticketFromApi((await _api.closeSupportTicket(ticketId: id)).data!),
  );

  Future<SupportTicket> rate(String id, int rating) => _guard(() async {
    final r = await _api.rateSupportTicket(
      ticketId: id,
      rateSupportTicketRequest: api.RateSupportTicketRequest(rating: rating),
    );
    return ticketFromApi(r.data!);
  });
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw AppFailure.from(e);
  }
}

SupportTicket ticketFromApi(api.SupportTicket t) => SupportTicket(
  id: t.id,
  closed: t.status == api.SupportTicketStatusEnum.closed,
  closedAt: t.closedAt?.toLocal(),
  rating: t.rating,
);

SupportMessage messageFromApi(api.SupportMessage m) => SupportMessage(
  id: m.id,
  clientId: m.clientId,
  // `.value`: the generated name of `operator` is `operator_`.
  author: MessageAuthor.values.byName(m.author.value),
  text: m.text,
  hasPhoto: m.hasPhoto,
  createdAt: m.createdAt.toLocal(),
  edited: m.editedAt != null,
  deleted: m.deletedAt != null,
);

/// Socket payloads have the REST shapes (spec support-chat).
SupportMessage messageFromJson(Map<String, dynamic> json) =>
    messageFromApi(api.SupportMessage.fromJson(json));

SupportTicket ticketFromJson(Map<String, dynamic> json) =>
    ticketFromApi(api.SupportTicket.fromJson(json));
