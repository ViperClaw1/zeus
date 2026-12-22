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
  Future<Uint8List> photo(String ticketId, String messageId) async =>
      lastPhoto ?? Uint8List(0);

  @override
  Future<SupportTicket> close(String id) async =>
      current = SupportTicket(id: id, closed: true, rating: null, closedAt: at);

  @override
  Future<SupportTicket> rate(String id, int rating) async => current =
      SupportTicket(id: id, closed: true, rating: rating, closedAt: at);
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
