import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/domain/partner_profile.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';

final partnerRepositoryProvider = Provider<PartnerRepository>(
  (ref) => PartnerRepository(ref.watch(zeusApiProvider).getPartnerApi()),
);

/// Wraps the generated PartnerApi (`/partner/*`); every error leaves as
/// [AppFailure]. The server takes the partner from the token.
class PartnerRepository {
  PartnerRepository(this._api);

  final api.PartnerApi _api;

  Future<PartnerDashboard> dashboard(StatsPeriod period) async {
    final d = await _get(_api.getPartnerDashboard(period: period.name));
    final month = d.closedMonth;
    return PartnerDashboard(
      revenue: d.revenue,
      sessions: d.sessions,
      energyWh: d.energyWh,
      closedMonth: month == null ? null : _month(month),
      partnerShare: d.partnerShare,
      owed: d.owed,
    );
  }

  Future<List<PartnerStation>> stations() async => [
    for (final s in await _get(_api.listPartnerStations()))
      _station(
        id: s.id,
        number: s.number,
        address: s.address ?? s.name,
        online: s.online,
        enabled: s.enabled,
        maxPowerKw: s.maxPowerKw,
        connectors: s.connectors,
      ),
  ];

  Future<PartnerStationCard> station(String id) async {
    final s = await _get(_api.getPartnerStation(stationId: id));
    return PartnerStationCard(
      station: _station(
        id: s.id,
        number: s.number,
        address: s.address ?? s.name,
        online: s.online,
        enabled: s.enabled,
        maxPowerKw: s.maxPowerKw,
        connectors: s.connectors,
      ),
      photos: s.photos ?? const [],
      pricePerKwh: s.tariff.pricePerKwh,
    );
  }

  /// Newest first, 20 per page; `next` is null on the last one.
  Future<({List<PartnerSession> items, String? next})> sessions(
    String stationId, {
    String? cursor,
  }) async {
    final page = await _get(
      _api.listPartnerStationSessions(stationId: stationId, cursor: cursor),
    );
    return (items: page.items.map(_session).toList(), next: page.nextCursor);
  }

  Future<StationStats> stationStats(String id, StatsPeriod period) async {
    final s = await _get(
      _api.getPartnerStationStats(stationId: id, period: period.name),
    );
    return StationStats(
      period: period,
      from: almatyTime(s.from),
      to: almatyTime(s.to),
      totals: _totals(s.totals),
      previous: _totals(s.previous),
      series: [
        for (final b in s.series)
          StatsBucket(
            from: almatyTime(b.from),
            revenue: b.revenue,
            sessions: b.sessions,
            energyWh: b.energyWh,
          ),
      ],
      connectors: {
        for (final c in s.connectors)
          c.connectorId: (sessions: c.sessions, energyWh: c.energyWh),
      },
    );
  }

  /// Soft Reset; the server waits for the station's answer up to 40 s.
  Future<ResetResult> reset(String id) async {
    final o = await _get(_api.resetPartnerStation(stationId: id));
    return ResetResult.values.byName(o.status.value);
  }

  Future<List<StationAccrual>> accruals() async => [
    for (final m in await _get(_api.listPartnerAccruals()))
      StationAccrual(
        number: m.number,
        month: _month(m.month),
        revenue: m.revenue,
        opex: [for (final o in m.opex) (item: o.item, amount: o.amount)],
        shareBase: m.shareBase,
        rateBp: m.partnerRateBp,
        share: m.partnerShare,
      ),
  ];

  Future<Payouts> payouts() async {
    final p = await _get(_api.listPartnerPayouts());
    return Payouts(
      owed: p.owed,
      items: [
        for (final i in p.items)
          Payout(
            id: i.id,
            amount: i.amount,
            reference: i.reference,
            paidOn: i.paidOn,
          ),
      ],
    );
  }

  Future<PartnerProfile> profile() async {
    final p = await _get(_api.getPartnerProfile());
    return PartnerProfile(
      phone: p.phone,
      stationsTotal: p.stationsTotal,
      ratesBp: p.ratesBp,
      name: p.name,
      taxId: p.taxId,
      contactName: p.contactName,
      email: p.email,
      bankName: p.bankName,
      bankAccount: p.bankAccount,
      contractNumber: p.contractNumber,
      contractFrom: p.contractFrom,
      contractTo: p.contractTo,
    );
  }

  Future<List<PartnerDocument>> documents() async => [
    for (final d in await _get(_api.listPartnerDocuments()))
      PartnerDocument(id: d.id, title: d.title, sizeBytes: d.sizeBytes),
  ];

  Future<Uint8List> document(String id) =>
      _get(_api.getPartnerDocument(documentId: id));

  /// Excel for [from]…[to], both days included (Almaty), 366 days at most.
  /// Null [stationId] — all stations.
  Future<Uint8List> report({
    required DateTime from,
    required DateTime to,
    String? stationId,
  }) => _get(_api.getPartnerReport(from: from, to: to, stationId: stationId));

  static Future<T> _get<T>(Future<Response<T>> request) async {
    try {
      return (await request).data as T;
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

/// «2026-11» → its first day.
DateTime _month(String month) => DateTime.parse('$month-01');

PartnerStation _station({
  required String id,
  required String number,
  required String address,
  required bool online,
  required bool enabled,
  required num maxPowerKw,
  required List<api.Connector> connectors,
}) => PartnerStation(
  id: id,
  number: number,
  address: address,
  online: online,
  enabled: enabled,
  maxPowerKw: maxPowerKw.round(),
  connectors: [
    for (final c in connectors)
      PartnerConnector(
        id: c.id,
        number: c.ocppConnectorId,
        type: switch (c.type) {
          api.ConnectorType.CCS2 => 'CCS2',
          api.ConnectorType.TYPE2 => 'Type 2',
          api.ConnectorType.GBT => 'GB/T',
          api.ConnectorType.CHADEMO => 'CHAdeMO',
        },
        powerKw: c.powerKw.round(),
        status: PartnerConnectorStatus.values.byName(c.status.value),
      ),
  ],
);

PartnerSession _session(api.ChargingSession s) {
  final ended = s.endedAt;
  return PartnerSession(
    id: s.id,
    connectorId: s.connectorId,
    startedAt: almatyTime(s.startedAt),
    endedAt: ended == null ? null : almatyTime(ended),
    active:
        s.status != api.SessionStatus.completed &&
        s.status != api.SessionStatus.failed,
    energyWh: s.energyWh ?? 0,
    cost: s.cost ?? 0,
  );
}

StatsTotals _totals(api.StatsTotals t) => StatsTotals(
  revenue: t.revenue,
  energyWh: t.energyWh,
  sessions: t.sessions,
  failedSessions: t.failedSessions,
  chargeSeconds: t.chargeSeconds,
);
