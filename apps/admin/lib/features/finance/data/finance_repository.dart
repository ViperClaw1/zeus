import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/app/stats_from_api.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/finance/domain/station_month.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => FinanceRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// Wraps the generated AdminApi; every error leaves as [AppFailure].
class FinanceRepository {
  FinanceRepository(this._api);

  final api.AdminApi _api;

  /// The period [date] falls into; null — the current one (Almaty).
  Future<NetworkStats> network(StatsPeriod period, DateTime? date) =>
      _call(() async {
        final res = await _api.getNetworkStats(period: period.name, date: date);
        return networkStatsFromApi(period, res.data!);
      });

  /// [month] here and below — `YYYY-MM`, Almaty.
  Future<StationMonth> month(String stationId, String month) => _call(
    () async => stationMonthFromApi(
      (await _api.getStationMonth(stationId: stationId, month: month)).data!,
    ),
  );

  Future<void> addOpex(
    String stationId,
    String month,
    String item,
    int amount,
  ) => _call(
    () => _api.addStationOpex(
      stationId: stationId,
      month: month,
      opexInput: api.OpexInput(item: item, amount: amount),
    ),
  );

  Future<void> deleteOpex(String stationId, String month, String opexId) =>
      _call(
        () => _api.deleteStationOpex(
          stationId: stationId,
          month: month,
          opexId: opexId,
        ),
      );

  /// Accrues the partner's share; can't be undone.
  Future<void> closeMonth(String stationId, String month) =>
      _call(() => _api.closeStationMonth(stationId: stationId, month: month));

  /// The owners of stations, by name: the accountant has no access to the
  /// users. A partner left without stations is not here.
  Future<List<PayoutPartner>> partners() => _call(() async {
    final count = <String, int>{};
    final names = <String, String>{};
    for (final s in (await _api.listAdminStations()).data!) {
      final id = s.partnerId;
      if (id == null) continue;
      count[id] = (count[id] ?? 0) + 1;
      names[id] = s.partnerName ?? '—';
    }
    return [
      for (final id in names.keys)
        PayoutPartner(id: id, name: names[id]!, stations: count[id]!),
    ]..sort((a, b) => a.name.compareTo(b.name));
  });

  Future<PartnerPayouts> payouts(String partnerId) => _call(() async {
    final p = (await _api.listAdminPartnerPayouts(partnerId: partnerId)).data!;
    return PartnerPayouts(
      owed: p.owed,
      items: [
        for (final i in p.items)
          Payout(amount: i.amount, reference: i.reference, paidOn: i.paidOn),
      ],
    );
  });

  Future<PartnerRequisites> requisites(String partnerId) => _call(() async {
    final p = (await _api.getAdminPartnerProfile(partnerId: partnerId)).data!;
    return PartnerRequisites(
      company: p.name,
      taxId: p.taxId,
      bankName: p.bankName,
      bankAccount: p.bankAccount,
      contractNumber: p.contractNumber,
    );
  });

  /// Writes down a transfer already made; can't be undone.
  Future<void> recordPayout(String partnerId, Payout p) => _call(
    () => _api.recordPartnerPayout(
      partnerId: partnerId,
      payoutInput: _PayoutInput(
        amount: p.amount,
        reference: p.reference,
        paidOn: p.paidOn,
      ),
    ),
  );

  /// `GET /admin/reports.xlsx`: the whole network, [from]..[to] inclusive
  /// (Almaty days).
  Future<Uint8List> report(DateTime from, DateTime to) => _call(
    () async => (await _api.getAdminReport(from: from, to: to)).data!,
  );

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

/// `paidOn` is `format: date`, but the generated model writes it with the time
/// — 400 `validation_failed`.
class _PayoutInput extends api.PayoutInput {
  _PayoutInput({
    required super.amount,
    required super.reference,
    required super.paidOn,
  });

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'paidOn': paidOn.toIso8601String().substring(0, 10),
  };
}

NetworkStats networkStatsFromApi(StatsPeriod period, api.NetworkStats s) =>
    NetworkStats(
      period: period,
      from: almatyTime(s.from),
      to: almatyTime(s.to),
      totals: statsTotalsFromApi(s.totals),
      previous: statsTotalsFromApi(s.previous),
      series: statsSeriesFromApi(s.series),
      stations: [
        for (final i in s.stations)
          StationIncome(
            id: i.stationId,
            number: i.number,
            address: i.address ?? i.name,
            revenue: i.revenue,
            energyWh: i.energyWh,
            sessions: i.sessions,
          ),
      ],
    );

StationMonth stationMonthFromApi(api.StationMonth m) => StationMonth(
  revenue: m.revenue,
  opex: [
    for (final o in m.opex) OpexItem(id: o.id, item: o.item, amount: o.amount),
  ],
  opexTotal: m.opexTotal,
  shareBase: m.shareBase,
  rateBp: m.partnerRateBp,
  share: m.partnerShare,
  closedAt: switch (m.closedAt) {
    final at? => almatyTime(at),
    null => null,
  },
);
