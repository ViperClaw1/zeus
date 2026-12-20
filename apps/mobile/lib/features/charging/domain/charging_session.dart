/// `SessionStatus` in the API (state machine: charging-session.md).
enum SessionStatus {
  pending,
  authorized,
  charging,
  stopping,
  completed,
  failed,
}

/// A charging session (`ChargingSession` in the API). Money in tiyn.
class ChargingSession {
  const ChargingSession({
    required this.id,
    required this.status,
    required this.stationId,
    required this.connectorId,
    required this.startedAt,
    this.endedAt,
    this.energyWh = 0,
    this.powerW = 0,
    this.socPercent,
    this.cost = 0,
    this.failureReason,
    this.stopReason,
    this.receiptUrl,
  });

  final String id;
  final SessionStatus status;
  final String stationId;
  final String connectorId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int energyWh;
  final int powerW;

  /// Only when the station sends it.
  final int? socPercent;
  final int cost;

  /// `station_rejected`, `station_unreachable`, `start_timeout`, `cancelled`,
  /// `station_offline`, `station_reset`.
  final String? failureReason;

  /// Stopped by the system: `low_balance` — the money has run out.
  final String? stopReason;

  /// Fiscal receipt (Webkassa); `null` until it is issued.
  final String? receiptUrl;

  /// Not final yet: the screen keeps refreshing and offers «Завершить».
  bool get active => switch (status) {
    SessionStatus.completed || SessionStatus.failed => false,
    _ => true,
  };

  /// The station has not started yet.
  bool get starting =>
      status == SessionStatus.pending || status == SessionStatus.authorized;

  /// Charging time so far, or in total once ended.
  Duration elapsed(DateTime now) => (endedAt ?? now).difference(startedAt);

  /// Stopped because about 100 ₸ is left on the balance: offer a top-up.
  bool get lowBalance => stopReason == 'low_balance';

  /// The station was lost while charging (link or power): closed on the last
  /// reading, charging again is a new session.
  bool get interrupted =>
      failureReason == 'station_offline' || failureReason == 'station_reset';

  /// No meter reading yet: the first one takes ten seconds or so.
  bool get waitingForReading => socPercent == null && energyWh == 0;

  /// The gauge: SoC when the station sends it, else the share of [money]
  /// (the balance at the start, tiyn) spent.
  double progress(int? money) => socPercent != null
      ? socPercent! / 100
      : money == null || money <= 0
      ? 0
      : cost / money;
}
