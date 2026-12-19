import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/app.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_admin/app/stations_socket.dart';
import 'package:zeus_admin/features/auth/data/auth_repository.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_core/zeus_core.dart';

/// Scripted repository: set the next failure, read what was called.
class FakeAuthRepository implements AuthRepository {
  AppFailure? otpFailure;
  AppFailure? verifyFailure;
  Role role = Role.admin;
  final calls = <String>[];

  @override
  Future<void> requestOtp(String phone) async {
    calls.add('otp $phone');
    if (otpFailure case final f?) throw f;
  }

  @override
  Future<Role> verify(String phone, String code) async {
    calls.add('verify $phone $code');
    if (verifyFailure case final f?) throw f;
    return role;
  }

  @override
  Future<void> logout() async => calls.add('logout');
}

/// Scripted stations: [stations] for `list`, [outcome] or [failure] for
/// `reset`; [resets] records ids.
class FakeStationsRepository implements StationsRepository {
  FakeStationsRepository([List<AdminStation>? stations])
    : stations = stations ?? [station()];

  List<AdminStation> stations;
  int lists = 0;
  final resets = <String>[];
  ({CommandResult result, String? reason}) outcome = (
    result: CommandResult.accepted,
    reason: null,
  );
  AppFailure? failure;

  @override
  Future<List<AdminStation>> list() async {
    lists++;
    return stations;
  }

  /// [fresh] answers `get` when set (a newer server copy), else the listed one.
  AdminStation? fresh;

  @override
  Future<AdminStation> get(String id) async =>
      fresh ?? stations.firstWhere((s) => s.id == id);

  @override
  Future<({CommandResult result, String? reason})> reset(String id) async {
    resets.add(id);
    if (failure case final f?) throw f;
    return outcome;
  }

  /// [toggles] records `id enabled`; answers the listed station switched.
  final toggles = <String>[];

  @override
  Future<AdminStation> setEnabled(String id, {required bool enabled}) async {
    toggles.add('$id $enabled');
    if (failure case final f?) throw f;
    final s = stations.firstWhere((s) => s.id == id);
    final l = s.live;
    return s.withLive(
      StationLive(
        id: id,
        online: l.online,
        enabled: enabled,
        availableConnectors: l.availableConnectors,
        totalConnectors: l.totalConnectors,
        connectors: l.connectors,
      ),
    );
  }
}

/// A connector: CCS2 120 kW DC unless told otherwise.
AdminConnector plug(
  ConnectorStatus status, {
  ConnectorType type = ConnectorType.ccs2,
  int powerKw = 120,
}) => AdminConnector(
  number: null,
  type: type,
  powerKw: powerKw,
  dc: true,
  status: status,
);

/// A station row; `connectors` (statuses of default plugs) default to one
/// free, `plugs` replace them.
AdminStation station({
  String id = 's1',
  String number = 'ZEUS #24',
  String address = 'пр. Манаса, 101',
  bool online = true,
  bool enabled = true,
  List<ConnectorStatus> connectors = const [ConnectorStatus.available],
  List<AdminConnector>? plugs,
  String? partnerId,
  String? partnerName,
  bool barrier = false,
  bool idleFee = false,
  List<ActiveCharge> charges = const [],
}) {
  final all = plugs ?? [for (final c in connectors) plug(c)];
  return AdminStation(
    id: id,
    number: number,
    name: 'Манаса',
    address: address,
    maxPowerKw: 120,
    pricePerKwh: 1950,
    partnerId: partnerId,
    partnerName: partnerName,
    hasBarrier: barrier,
    idleFee: idleFee,
    activeCharges: charges,
    live: StationLive(
      id: id,
      online: online,
      enabled: enabled,
      availableConnectors: all
          .where((c) => c.status == ConnectorStatus.available)
          .length,
      totalConnectors: all.length,
      connectors: all,
    ),
  );
}

/// Scripted stats: [stats] answers by period, [failure] fails; [calls]
/// records `period date`.
class FakeFinanceRepository implements FinanceRepository {
  FakeFinanceRepository({NetworkStats Function(StatsPeriod period)? stats})
    : stats = stats ?? ((period) => networkStats(period: period));

  final NetworkStats Function(StatsPeriod period) stats;
  final calls = <String>[];
  AppFailure? failure;

  @override
  Future<NetworkStats> network(StatsPeriod period, DateTime? date) async {
    calls.add('${period.name} $date');
    if (failure case final f?) throw f;
    return stats(period);
  }
}

/// November 2026. [days] — revenue of each bar in thousands of ₸ (1 each by
/// default), [previous] — of the period before. Six stations: the first has
/// half of the revenue, the rest share the other half.
NetworkStats networkStats({
  StatsPeriod period = StatsPeriod.month,
  List<int>? days,
  int previous = 20,
}) {
  final bars = days ?? List.filled(30, 1);
  final total = bars.fold(0, (a, b) => a + b) * 100000;
  final from = DateTime.utc(2026, 11);
  StatsTotals totals(int revenue) => StatsTotals(
    revenue: revenue,
    energyWh: revenue ~/ 2,
    sessions: revenue ~/ 100000,
  );
  return NetworkStats(
    period: period,
    from: from,
    to: DateTime.utc(2026, 12),
    totals: totals(total),
    previous: totals(previous * 100000),
    series: [
      for (final (i, v) in bars.indexed)
        StatsBucket(
          from: period == StatsPeriod.day
              ? from.add(Duration(hours: i))
              : from.add(Duration(days: i)),
          revenue: v * 100000,
          sessions: v,
        ),
    ],
    stations: [
      for (var n = 1; n <= 6; n++)
        StationIncome(
          number: n,
          address: 'пр. Абая, $n',
          revenue: n == 1 ? total ~/ 2 : total ~/ 10,
          energyWh: 46200,
          sessions: 3,
        ),
    ],
  );
}

/// The whole admin app at 1440×900 with fake repositories and no socket.
Future<ProviderContainer> pumpAdmin(
  WidgetTester tester, {
  required bool signedIn,
  Role role = Role.admin,
  FakeAuthRepository? auth,
  FakeStationsRepository? stations,
  FakeFinanceRepository? finance,
}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://localhost/v1'),
      ),
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
      stationsRepositoryProvider.overrideWithValue(
        stations ?? FakeStationsRepository(),
      ),
      financeRepositoryProvider.overrideWithValue(
        finance ?? FakeFinanceRepository(),
      ),
      stationsSocketProvider.overrideWithValue(null),
    ],
  );
  addTearDown(container.dispose);
  container.read(sessionProvider.notifier).state = signedIn ? role : null;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const ZeusAdminApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
