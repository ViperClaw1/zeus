import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';

final sessionsRepositoryProvider = Provider<SessionsRepository>(
  (ref) => SessionsRepository(ref.watch(zeusApiProvider).getSessionsApi()),
);

/// Wraps the generated SessionsApi; every error leaves as [AppFailure].
class SessionsRepository {
  SessionsRepository(this._api);

  final api.SessionsApi _api;

  /// `POST /sessions` → the new session id. The same [idempotencyKey]
  /// returns the same session: a retry never starts a second one.
  Future<String> start({
    required String connectorId,
    required ChargeLimit limit,
    required String idempotencyKey,
  }) async {
    try {
      final res = await _api.startSession(
        idempotencyKey: idempotencyKey,
        startSessionRequest: startRequest(connectorId, limit),
      );
      return res.data!.id;
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  /// `GET /sessions/{id}`: the whole session (a foreign id is 404).
  Future<ChargingSession> get(String id) async {
    try {
      return sessionFromApi((await _api.getSession(sessionId: id)).data!);
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  /// `GET /sessions`: own sessions, newest first, 20 per page; `next` is
  /// `null` on the last page.
  Future<({List<ChargingSession> items, String? next})> history({
    String? cursor,
  }) async {
    try {
      final page = (await _api.listSessions(cursor: cursor)).data!;
      return (
        items: page.items.map(sessionFromApi).toList(),
        next: page.nextCursor,
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  /// `POST /sessions/{id}/stop`: 202, RemoteStop sent (before the start —
  /// cancelled); 409 `session_finished` once it has ended.
  Future<void> stop(String id) async {
    try {
      await _api.stopSession(sessionId: id);
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

/// Exactly one limit field is sent (`maxProperties: 1`).
api.StartSessionRequest startRequest(String connectorId, ChargeLimit l) =>
    api.StartSessionRequest(
      connectorId: connectorId,
      limit: api.StartSessionRequestLimit(
        amount: l.unit == LimitUnit.money ? l.value : null,
        energyWh: l.unit == LimitUnit.energy ? l.value : null,
      ),
    );

/// A `session.update` payload (the same schema as `GET /sessions/{id}`).
ChargingSession sessionFromJson(Object? json) => sessionFromApi(
  api.ChargingSession.fromJson(json! as Map<String, dynamic>),
);

ChargingSession sessionFromApi(api.ChargingSession s) => ChargingSession(
  id: s.id,
  status: SessionStatus.values.byName(s.status.value),
  stationId: s.stationId,
  connectorId: s.connectorId,
  startedAt: s.startedAt,
  endedAt: s.endedAt,
  energyWh: s.energyWh ?? 0,
  powerW: s.powerW ?? 0,
  socPercent: s.socPercent,
  cost: s.cost ?? 0,
  holdAmount: s.holdAmount ?? 0,
  failureReason: s.failureReason,
  stopReason: s.stopReason,
  receiptUrl: s.receiptUrl,
);
