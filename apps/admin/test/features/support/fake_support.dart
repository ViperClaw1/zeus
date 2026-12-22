import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/support_socket.dart';
import 'package:zeus_admin/features/support/data/support_repository.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';

AdminTicket aTicket({
  String id = 'a1b2c3d4-0000-0000-0000-000000000001',
  bool closed = false,
  String? name = 'Нурлан Бакиров',
  String? subject = 'Шлагбаум не открывается',
  SupportTopic topic = SupportTopic.charging,
  Role role = Role.client,
}) => AdminTicket(
  id: id,
  closed: closed,
  topic: topic,
  createdAt: FakeSupport.at,
  lastMessageAt: FakeSupport.at,
  userId: 'u1',
  phone: '+77005501122',
  name: name,
  role: role,
  subject: subject,
);

/// In-memory server: tickets, messages with `clientId` dedup, failures on demand.
class FakeSupport implements SupportRepository {
  FakeSupport([List<AdminTicket>? tickets]) : tickets = tickets ?? [aTicket()];

  static final DateTime at = almatyTime(DateTime.now()).subtract(
    const Duration(minutes: 5),
  );

  List<AdminTicket> tickets;
  final stored = <SupportMessage>[];
  final calls = <String>[];
  String? nextCursor;
  PickedFile? lastPhoto;

  /// Thrown by the next [send] calls while set.
  AppFailure? sendFailure;

  SupportMessage user(String text) {
    final m = SupportMessage(
      id: 'u${stored.length}',
      author: MessageAuthor.user,
      text: text,
      createdAt: at,
    );
    stored.insert(0, m);
    return m;
  }

  @override
  Future<TicketsPage> list({
    TicketStatus? status,
    String q = '',
    String? cursor,
  }) async {
    calls.add('list ${status?.name} "$q" $cursor');
    final items = tickets
        .where(
          (t) => status == null || t.closed == (status == TicketStatus.closed),
        )
        .toList();
    return (items: items, nextCursor: cursor == null ? nextCursor : null);
  }

  @override
  Future<AdminTicket> ticket(String id) async =>
      tickets.firstWhere((t) => t.id == id);

  @override
  Future<SupportSummary> summary() async => (
    open: tickets.where((t) => !t.closed).length,
    closed: tickets.where((t) => t.closed).length,
    rating: 4.75,
    rated: 3,
  );

  @override
  Future<List<SupportMessage>> messages(String ticketId) async => [...stored];

  @override
  Future<SupportMessage> send(
    String ticketId, {
    required String clientId,
    String? text,
    PickedFile? photo,
  }) async {
    calls.add('send $clientId');
    if (photo != null) lastPhoto = photo;
    if (sendFailure case final f?) throw f;
    final known = stored.where((m) => m.clientId == clientId).firstOrNull;
    if (known != null) return known;
    final m = SupportMessage(
      id: 'm${stored.length}',
      clientId: clientId,
      author: MessageAuthor.operator,
      text: text,
      hasPhoto: photo != null,
      createdAt: at,
    );
    stored.insert(0, m);
    return m;
  }

  @override
  Future<Uint8List> photo(String ticketId, String messageId) async =>
      lastPhoto?.bytes ?? Uint8List(0);

  @override
  Future<AdminTicket> close(AdminTicket t) async {
    calls.add('close ${t.id}');
    final closed = t.withState(closed: true, closedAt: at, lastMessageAt: at);
    tickets = [for (final x in tickets) x.id == t.id ? closed : x];
    return closed;
  }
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
