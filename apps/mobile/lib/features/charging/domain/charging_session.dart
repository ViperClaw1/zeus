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
    this.holdAmount = 0,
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

  /// The hold for this session: the limit in tiyn.
  final int holdAmount;

  /// `station_rejected`, `station_unreachable`, `start_timeout`, `cancelled`,
  /// `station_offline`, `station_reset`.
  final String? failureReason;

  /// Stopped by the system: `low_balance` (the money limit is spent) or
  /// `limit_reached` (the kWh limit).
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

  /// What is left of the hold: `holdAmount − cost`, never below 0.
  int get holdLeft => holdAmount - cost < 0 ? 0 : holdAmount - cost;

  /// Less than 100 ₸ of the hold left while charging: the system stops the
  /// session when the hold runs out, the screen warns first (spec
  /// charging-session «Остаток средств»).
  bool get lowHold =>
      status == SessionStatus.charging &&
      holdAmount > 0 &&
      holdLeft < lowHoldTiyn;

  /// 100 ₸.
  static const lowHoldTiyn = 10000;

  /// The gauge: SoC when the station sends it, else the share of the limit
  /// spent (cost / hold).
  double get progress => socPercent != null
      ? socPercent! / 100
      : holdAmount <= 0
      ? 0
      : cost / holdAmount;
}
