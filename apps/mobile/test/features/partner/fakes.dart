import 'dart:async';
import 'dart:typed_data';

import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/data/partner_repository.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/domain/partner_profile.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';

/// Amounts as [formatTenge] writes them: no-break spaces.
String nb(String text) =>
    text.replaceAll(RegExp(r'(?<=\d) (?=\d{3}|₸)'), '\u00A0');

PartnerConnector connector(
  String id,
  int number,
  PartnerConnectorStatus status,
) => PartnerConnector(
  id: id,
  number: number,
  type: 'CCS2',
  powerKw: 120,
  status: status,
);

PartnerStation partnerStation(
  String id, {
  bool online = true,
  bool enabled = true,
  List<PartnerConnector>? connectors,
}) => PartnerStation(
  id: id,
  number: 'ZEUS #$id',
  address: 'Абая $id',
  online: online,
  enabled: enabled,
  maxPowerKw: 120,
  connectors:
      connectors ??
      [
        connector('$id-1', 1, PartnerConnectorStatus.charging),
        connector('$id-2', 2, PartnerConnectorStatus.available),
      ],
);

/// Scripted `/partner/*`: a failure by method name in [failures], what was
/// asked in [calls].
class FakePartner implements PartnerRepository {
  final failures = <String, AppFailure>{};
  final calls = <String>[];

  List<PartnerStation> stationList = [
    partnerStation('24'),
    partnerStation('21', online: false),
  ];
  Map<String?, ({List<PartnerSession> items, String? next})> pages = {
    null: (
      items: [
        PartnerSession(
          id: 'a',
          connectorId: '24-1',
          startedAt: DateTime.utc(2026, 11, 20, 14, 20),
          endedAt: DateTime.utc(2026, 11, 20, 14, 58),
          active: false,
          energyWh: 32000,
          cost: 384000,
        ),
      ],
      next: null,
    ),
  };
  StatsTotals previous = const StatsTotals(
    revenue: 0,
    energyWh: 40000,
    sessions: 1,
  );
  ResetResult resetResult = ResetResult.accepted;

  /// Holds the Reset until completed.
  Completer<void>? resetGate;
  List<StationAccrual> accrualList = [
    StationAccrual(
      number: 'ZEUS #24',
      month: DateTime(2026, 11),
      revenue: 60000000,
      opex: const [(item: 'Аренда', amount: 20000000)],
      shareBase: 40000000,
      rateBp: 5000,
      share: 20000000,
    ),
  ];
  Payouts payoutList = Payouts(
    owed: 4570000,
    items: [
      Payout(
        id: 'p1',
        amount: 15430000,
        reference: '1182',
        paidOn: DateTime(2026, 12, 17),
      ),
    ],
  );
  PartnerProfile profileData = PartnerProfile(
    phone: '+77012223344',
    stationsTotal: 2,
    ratesBp: const [5000],
    name: 'ТОО «Энерджи Плюс»',
    contactName: 'Данияр',
    contractNumber: '18/07-24',
    contractFrom: DateTime(2026, 7, 18),
  );
  List<PartnerDocument> documentList = const [
    PartnerDocument(id: 'd1', title: 'Договор № 18/07-24', sizeBytes: 655360),
  ];

  void _call(String name, [Object? args]) {
    calls.add(args == null ? name : '$name $args');
    if (failures[name] case final f?) throw f;
  }

  @override
  Future<PartnerDashboard> dashboard(StatsPeriod period) async {
    _call('dashboard', period.name);
    return PartnerDashboard(
      revenue: (period.index + 1) * 1000000,
      sessions: 12,
      energyWh: 410200,
      closedMonth: DateTime(2026, 11),
      partnerShare: 20000000,
      owed: 4570000,
    );
  }

  @override
  Future<List<PartnerStation>> stations() async {
    _call('stations');
    return stationList;
  }

  @override
  Future<PartnerStationCard> station(String id) async {
    _call('station', id);
    return PartnerStationCard(
      station: stationList.firstWhere((s) => s.id == id),
      photos: const [],
      pricePerKwh: 12000,
    );
  }

  @override
  Future<({List<PartnerSession> items, String? next})> sessions(
    String stationId, {
    String? cursor,
  }) async {
    _call('sessions', cursor);
    return pages[cursor]!;
  }

  @override
  Future<StationStats> stationStats(String id, StatsPeriod period) async {
    _call('stats', '$id ${period.name}');
    final from = DateTime.utc(2026, 11, 20);
    return StationStats(
      period: period,
      from: from,
      to: from.add(const Duration(days: 1)),
      totals: const StatsTotals(
        revenue: 720000,
        energyWh: 60000,
        sessions: 2,
        chargeSeconds: 4800,
      ),
      previous: previous,
      series: [
        for (var h = 0; h < 24; h++)
          StatsBucket(
            from: from.add(Duration(hours: h)),
            revenue: 0,
            sessions: 0,
            energyWh: h == 14 ? 50000 : (h == 9 ? 10000 : 0),
          ),
      ],
      connectors: const {'24-1': (sessions: 2, energyWh: 60000)},
    );
  }

  @override
  Future<ResetResult> reset(String id) async {
    _call('reset', id);
    await resetGate?.future;
    return resetResult;
  }

  @override
  Future<List<StationAccrual>> accruals() async {
    _call('accruals');
    return accrualList;
  }

  @override
  Future<Payouts> payouts() async {
    _call('payouts');
    return payoutList;
  }

  @override
  Future<PartnerProfile> profile() async {
    _call('profile');
    return profileData;
  }

  @override
  Future<List<PartnerDocument>> documents() async {
    _call('documents');
    return documentList;
  }

  @override
  Future<Uint8List> document(String id) async {
    _call('document', id);
    return Uint8List(3);
  }

  @override
  Future<Uint8List> report({
    required DateTime from,
    required DateTime to,
    String? stationId,
  }) async {
    _call('report', stationId ?? 'all');
    return Uint8List(5);
  }
}
