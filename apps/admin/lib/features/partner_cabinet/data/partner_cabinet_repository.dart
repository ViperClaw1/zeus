import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/partner_cabinet/domain/partner_cabinet.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final partnerCabinetRepositoryProvider = Provider<PartnerCabinetRepository>(
  (ref) => PartnerCabinetRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// What the partner sees on the home, read by the admin: the summary
/// (`/admin/partners/{id}/dashboard`), the stations with their numbers and
/// the payouts.
class PartnerCabinetRepository {
  PartnerCabinetRepository(this._api);

  final api.AdminApi _api;

  Future<PartnerCabinet> load(String partnerId, CabinetPeriod period) async {
    try {
      final summaryCall = _api.getAdminPartnerDashboard(
        partnerId: partnerId,
        period: period.name,
      );
      final stationsCall = _api.listAdminStations();
      final payoutsCall = _api.listAdminPartnerPayouts(partnerId: partnerId);
      // The first failure wins; the others are handled by the wait.
      await Future.wait<Object?>([summaryCall, stationsCall, payoutsCall]);
      final (summary, all, payouts) = (
        await summaryCall,
        await stationsCall,
        await payoutsCall,
      );
      final own = [
        for (final s in all.data ?? const <api.AdminStation>[])
          if (s.partnerId == partnerId) s,
      ];
      // ponytail: one stats call a station, as the partner's app does; a
      // partner has a handful. A per-partner stats endpoint if it grows.
      final stats = await Future.wait([
        for (final s in own)
          _api.getAdminStationStats(stationId: s.id, period: period.name),
      ]);
      final d = summary.data!;
      return PartnerCabinet(
        summary: CabinetSummary(
          revenue: d.revenue,
          sessions: d.sessions,
          energyWh: d.energyWh,
          closedMonth: d.closedMonth,
          partnerShare: d.partnerShare,
          owed: d.owed,
          online: d.stationsOnline,
          total: d.stationsTotal,
        ),
        stations: [
          for (final (i, s) in own.indexed)
            CabinetStation(
              id: s.id,
              number: s.number,
              address: s.address ?? s.name,
              online: s.online,
              enabled: s.enabled,
              revenue: stats[i].data!.totals.revenue,
              sessions: stats[i].data!.totals.sessions,
              energyWh: stats[i].data!.totals.energyWh,
            ),
        ],
        payouts: [
          for (final p in payouts.data!.items)
            Payout(amount: p.amount, reference: p.reference, paidOn: p.paidOn),
        ],
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}
