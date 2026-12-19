import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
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

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

NetworkStats networkStatsFromApi(StatsPeriod period, api.NetworkStats s) =>
    NetworkStats(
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
          ),
      ],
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

StatsTotals _totals(api.StatsTotals t) => StatsTotals(
  revenue: t.revenue,
  energyWh: t.energyWh,
  sessions: t.sessions,
);
