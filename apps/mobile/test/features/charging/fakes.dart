import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';

/// Scripted sessions API. [results]: what each start returns (an id or an
/// [AppFailure]); [snapshots]: what each GET returns, the last one repeats;
/// [stopFailure]: what a stop throws.
class FakeSessions implements SessionsRepository {
  FakeSessions([this.results = const [], this.snapshots = const []]);

  final List<Object> results;
  List<Object> snapshots;
  AppFailure? stopFailure;
  final keys = <String>[];
  int gets = 0;
  int stops = 0;

  @override
  Future<String> start({
    required String connectorId,
    required ChargeLimit limit,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    final r = results.removeAt(0);
    if (r is AppFailure) throw r;
    return r as String;
  }

  @override
  Future<ChargingSession> get(String id) async {
    final r = snapshots[gets < snapshots.length ? gets : snapshots.length - 1];
    gets++;
    if (r is AppFailure) throw r;
    return r as ChargingSession;
  }

  /// History pages by cursor (`null` — the first one).
  final pages = <String?, ({List<ChargingSession> items, String? next})>{};

  @override
  Future<({List<ChargingSession> items, String? next})> history({
    String? cursor,
  }) async => pages[cursor] ?? (items: <ChargingSession>[], next: null);

  @override
  Future<void> stop(String id) async {
    stops++;
    if (stopFailure case final f?) throw f;
  }
}

ChargingSession session({
  SessionStatus status = SessionStatus.charging,
  int energyWh = 2222,
  int powerW = 94000,
  int? soc,
  int cost = 26664,
  int hold = 100000,
  String? failure,
  String? stopReason,
  DateTime? startedAt,
  DateTime? endedAt,
  String id = 'sess-1',
  String? receiptUrl,
}) => ChargingSession(
  id: id,
  receiptUrl: receiptUrl,
  status: status,
  stationId: 's1',
  connectorId: 'c1',
  startedAt: startedAt ?? DateTime.now().subtract(const Duration(minutes: 18)),
  endedAt: endedAt,
  energyWh: energyWh,
  powerW: powerW,
  socPercent: soc,
  cost: cost,
  holdAmount: hold,
  failureReason: failure,
  stopReason: stopReason,
);
