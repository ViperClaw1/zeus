import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/paged_controller.dart';
import 'package:zeus_mobile/features/partner/data/partner_repository.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/domain/partner_profile.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';

// Everything is autoDispose: nothing of a partner is left after the logout.

final AutoDisposeFutureProviderFamily<PartnerDashboard, StatsPeriod>
partnerDashboardProvider = FutureProvider.autoDispose
    .family<PartnerDashboard, StatsPeriod>(
      (ref, period) => ref.watch(partnerRepositoryProvider).dashboard(period),
    );

final AutoDisposeFutureProvider<List<PartnerStation>> partnerStationsProvider =
    FutureProvider.autoDispose(
      (ref) => ref.watch(partnerRepositoryProvider).stations(),
    );

final AutoDisposeFutureProviderFamily<PartnerStationCard, String>
partnerStationProvider = FutureProvider.autoDispose
    .family<PartnerStationCard, String>(
      (ref, id) => ref.watch(partnerRepositoryProvider).station(id),
    );

typedef StationPeriod = ({String id, StatsPeriod period});

final AutoDisposeFutureProviderFamily<StationStats, StationPeriod>
partnerStatsProvider = FutureProvider.autoDispose
    .family<StationStats, StationPeriod>(
      (ref, q) =>
          ref.watch(partnerRepositoryProvider).stationStats(q.id, q.period),
    );

final AutoDisposeAsyncNotifierProviderFamily<
  PartnerSessionsController,
  Pages<PartnerSession>,
  String
>
partnerSessionsProvider = AsyncNotifierProvider.autoDispose
    .family<PartnerSessionsController, Pages<PartnerSession>, String>(
      PartnerSessionsController.new,
    );

/// Charges of one station page by page; the argument is the station id.
class PartnerSessionsController
    extends AutoDisposeFamilyAsyncNotifier<Pages<PartnerSession>, String>
    with Paged<PartnerSession> {
  @override
  Future<Pages<PartnerSession>> build(String arg) => firstPage();

  @override
  Future<({List<PartnerSession> items, String? next})> fetch(String? cursor) =>
      ref.read(partnerRepositoryProvider).sessions(arg, cursor: cursor);
}

final AutoDisposeFutureProvider<List<AccrualMonth>> partnerAccrualsProvider =
    FutureProvider.autoDispose(
      (ref) async =>
          accrualMonths(await ref.watch(partnerRepositoryProvider).accruals()),
    );

final AutoDisposeFutureProvider<Payouts> partnerPayoutsProvider =
    FutureProvider.autoDispose(
      (ref) => ref.watch(partnerRepositoryProvider).payouts(),
    );

final AutoDisposeFutureProvider<PartnerProfile> partnerProfileProvider =
    FutureProvider.autoDispose(
      (ref) => ref.watch(partnerRepositoryProvider).profile(),
    );

final AutoDisposeFutureProvider<List<PartnerDocument>>
partnerDocumentsProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(partnerRepositoryProvider).documents(),
);
