import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/support_socket.dart';
import 'package:zeus_mobile/features/support/data/support_repository.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';

/// In-memory server: tickets, messages with `clientId` dedup, failures on demand.
class FakeSupport implements SupportRepository {
  SupportTicket? current;
  final stored = <SupportMessage>[];
  final sends = <String>[];
  SupportTopic? openedWith;
  Uint8List? lastPhoto;

  /// Thrown by the next [send] calls while set.
  AppFailure? sendFailure;

  static final at = DateTime(2026, 12, 22, 9, 41);

  SupportMessage operator(String text) {
    final m = SupportMessage(
      id: 'op${stored.length}',
      author: MessageAuthor.operator,
      text: text,
      createdAt: at,
    );
    stored.insert(0, m);
    return m;
  }

  @override
  Future<SupportTicket?> latest() async => current;

  @override
  Future<SupportTicket> open(SupportTopic topic) async {
    openedWith ??= topic;
    return current ??= const SupportTicket(
      id: 't1',
      closed: false,
      rating: null,
    );
  }

  @override
  Future<SupportTicket> ticket(String id) async => current!;

  @override
  Future<List<SupportMessage>> messages(String ticketId) async => [...stored];

  @override
  Future<SupportMessage> send(
    String ticketId, {
    required String clientId,
    String? text,
    Uint8List? photo,
  }) async {
    sends.add(clientId);
    if (photo != null) lastPhoto = photo;
    if (sendFailure != null) throw sendFailure!;
    final known = stored.where((m) => m.clientId == clientId).firstOrNull;
    if (known != null) return known;
    final m = SupportMessage(
      id: 'm${stored.length}',
      clientId: clientId,
      author: MessageAuthor.user,
      text: text,
      hasPhoto: photo != null,
      createdAt: at,
    );
    stored.insert(0, m);
    return m;
  }

  @override
  Future<SupportMessage> edit(
    String ticketId,
    String messageId,
    String text,
  ) async => _replace(messageId, (m) => m.copy(text: text, edited: true));

  @override
  Future<SupportMessage> delete(String ticketId, String messageId) async =>
      _replace(messageId, (m) => m.copy(deleted: true));

  SupportMessage _replace(
    String id,
    SupportMessage Function(SupportMessage m) change,
  ) {
    final i = stored.indexWhere((m) => m.id == id);
    return stored[i] = change(stored[i]);
  }

  @override
  Future<Uint8List> photo(String ticketId, String messageId) async =>
      lastPhoto ?? Uint8List(0);

  @override
  Future<SupportTicket> close(String id) async =>
      current = SupportTicket(id: id, closed: true, rating: null, closedAt: at);

  @override
  Future<SupportTicket> rate(String id, int rating) async => current =
      SupportTicket(id: id, closed: true, rating: rating, closedAt: at);
}

extension on SupportMessage {
  /// What the server answers to an edit or a delete.
  SupportMessage copy({
    String? text,
    bool edited = false,
    bool deleted = false,
  }) => SupportMessage(
    id: id,
    clientId: clientId,
    author: author,
    text: deleted ? null : text ?? this.text,
    hasPhoto: !deleted && hasPhoto,
    createdAt: createdAt,
    edited: edited || this.edited,
    deleted: deleted,
  );
}

/// The socket of a chat, with the fake server side of each connection.
class FakeSupportSocket {
  final channels = <FakeChannel>[];

  late final socket = RealtimeSocket(
    url: Uri.parse('ws://test/v1/ws/support/t1'),
    token: ({rejected}) async => 'token',
    connect: (_) {
      final c = FakeChannel();
      channels.add(c);
      return c;
    },
    backoff: (_) => Duration.zero,
  );

  Override get override =>
      supportSocketProvider.overrideWith((ref, _) => socket);
}
