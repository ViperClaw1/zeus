import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_charge.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_core/zeus_core.dart';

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

  /// What the form starts from; [saves] — what it sent, with the id.
  StationDraft drafted = stationDraft();
  final saves = <(String?, StationDraft)>[];

  @override
  Future<StationDraft> draft(String id) async => drafted;

  /// Answers a station with the sent number and address, like the server.
  @override
  Future<AdminStation> save(String? id, StationDraft draft) async {
    saves.add((id, draft));
    if (failure case final f?) throw f;
    final saved = station(
      id: id ?? 'new',
      number: 'ZEUS #${draft.stationNo}',
      address: draft.address ?? '',
    );
    stations = [
      for (final s in stations)
        if (s.id != saved.id) s,
      saved,
    ];
    return saved;
  }

  /// [statsFailure] fails the stats; [statsCalls] records `id period date`.
  StationStats Function(StatsPeriod period) statsOf = (p) =>
      stationStats(period: p);
  AppFailure? statsFailure;
  final statsCalls = <String>[];

  @override
  Future<StationStats> stats(String id, StatsQuery query) async {
    statsCalls.add('$id ${query.period.name} ${query.date}');
    if (statsFailure case final f?) throw f;
    return statsOf(query.period);
  }

  final unlocks = <String>[];

  @override
  Future<StationOutcome> unlock(String id, String connectorId) async {
    unlocks.add('$id $connectorId');
    if (failure case final f?) throw f;
    return outcome;
  }

  /// Photos change the listed station.
  final photoCalls = <String>[];

  @override
  Future<AdminStation> addPhoto(String id, PickedFile file) async {
    photoCalls.add('add $id ${file.name}');
    if (failure case final f?) throw f;
    return _photos(id, (all) => [...all, 'http://localhost/${file.name}']);
  }

  @override
  Future<void> deletePhoto(String id, String url) async {
    photoCalls.add('delete $id $url');
    if (failure case final f?) throw f;
    _photos(id, (all) => [...all]..remove(url));
  }

  AdminStation _photos(String id, List<String> Function(List<String>) change) {
    final old = stations.firstWhere((s) => s.id == id);
    final s = station(
      id: id,
      number: old.number,
      photos: change(old.photos),
    );
    stations = [for (final e in stations) e.id == id ? s : e];
    return s;
  }

  /// [prices] records `ids price`; answers the stations with it.
  final prices = <String>[];

  @override
  Future<List<AdminStation>> setPrice(Set<String> ids, int pricePerKwh) async {
    prices.add('${ids.join(',')} $pricePerKwh');
    if (failure case final f?) throw f;
    stations = [
      for (final s in stations)
        ids.contains(s.id)
            ? station(id: s.id, number: s.number, price: pricePerKwh)
            : s,
    ];
    return [
      for (final s in stations)
        if (ids.contains(s.id)) s,
    ];
  }

  /// [sessions] by two, [chargesFailure] fails them; [chargeCalls] —
  /// `id cursor`.
  List<StationCharge> sessions = [];
  AppFailure? chargesFailure;
  final chargeCalls = <String>[];

  @override
  Future<StationCharges> charges(String id, {String? cursor}) async {
    chargeCalls.add('$id $cursor');
    if (chargesFailure case final f?) throw f;
    final from = cursor == null
        ? 0
        : sessions.indexWhere((c) => c.charge.id == cursor) + 1;
    final items = sessions.skip(from).take(2).toList();
    final more = sessions.length > from + 2;
    return (items: items, next: more ? items.last.charge.id : null);
  }

  AppFailure? partnersFailure;

  @override
  Future<List<StationPartner>> partners() async {
    if (partnersFailure case final f?) throw f;
    return const [
      (id: 'p1', name: 'ТОО Альфа'),
      (id: 'p2', name: 'ТОО Вольт'),
    ];
  }
}

/// ZEUS #24 as the form gets it: two connectors, no barrier, ZEUS's own.
StationDraft stationDraft({
  String? partnerId,
  int? rateBp,
  List<String>? barrierPhones,
}) => StationDraft(
  enabled: true,
  stationNo: 24,
  name: 'Манаса',
  address: 'пр. Манаса, 101',
  lat: 43.238,
  lon: 76.945,
  ocppId: 'SIM-1',
  partnerId: partnerId,
  partnerRateBp: rateBp,
  pricePerKwh: 1950,
  idleFeePerMinute: null,
  barrierPhones: barrierPhones,
  connectors: const [
    ConnectorDraft(
      number: 1,
      type: ConnectorType.ccs2,
      dc: true,
      powerKw: 120,
    ),
    ConnectorDraft(
      number: 2,
      type: ConnectorType.type2,
      dc: false,
      powerKw: 7.4,
    ),
  ],
);

/// A past day: 24 hours, 1 kWh at 10:00, 3 kWh at 14:00, two charges of 90
/// minutes in all and one interrupted; the day before — a half of it.
StationStats stationStats({StatsPeriod period = StatsPeriod.day}) {
  final from = DateTime.utc(2026, 11, 5);
  return StationStats(
    period: period,
    from: from,
    to: DateTime.utc(2026, 11, 6),
    totals: const StatsTotals(
      revenue: 48000000,
      energyWh: 4000,
      sessions: 2,
      failedSessions: 1,
      chargeSeconds: 5400,
    ),
    previous: const StatsTotals(
      revenue: 24000000,
      energyWh: 2000,
      sessions: 1,
    ),
    series: [
      for (var h = 0; h < 24; h++)
        StatsBucket(
          from: from.add(Duration(hours: h)),
          revenue: 0,
          sessions: h == 14 ? 2 : 0,
          energyWh: switch (h) {
            10 => 1000,
            14 => 3000,
            _ => 0,
          },
        ),
    ],
    connectors: const {'c1': (sessions: 2, energyWh: 4000)},
  );
}

/// A connector: CCS2 120 kW DC unless told otherwise.
AdminConnector plug(
  ConnectorStatus status, {
  ConnectorType type = ConnectorType.ccs2,
  int powerKw = 120,
}) => AdminConnector(
  id: 'c1',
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
  int price = 1950,
  List<String> photos = const [],
  List<ActiveCharge> charges = const [],
}) {
  final all = plugs ?? [for (final c in connectors) plug(c)];
  return AdminStation(
    id: id,
    number: number,
    name: 'Манаса',
    address: address,
    maxPowerKw: 120,
    pricePerKwh: price,
    partnerId: partnerId,
    partnerName: partnerName,
    barrierPhones: barrier ? const ['+77001234567'] : null,
    idleFeePerMinute: idleFee ? 2000 : 0,
    ocppId: 'SIM-1',
    photos: photos,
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
