import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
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
  Future<NetworkStats> network(StatsPeriod period, DateTime? date) async {
    try {
      final res = await _api.getNetworkStats(period: period.name, date: date);
      return networkStatsFromApi(period, res.data!);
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
            number: i.number,
            address: i.address ?? i.name,
            revenue: i.revenue,
            energyWh: i.energyWh,
            sessions: i.sessions,
          ),
      ],
    );

StatsTotals _totals(api.StatsTotals t) => StatsTotals(
  revenue: t.revenue,
  energyWh: t.energyWh,
  sessions: t.sessions,
);
