import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';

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
