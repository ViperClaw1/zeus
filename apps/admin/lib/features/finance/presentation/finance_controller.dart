import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/finance/domain/station_month.dart';

/// Chosen period and a day inside it; null — today.
typedef StatsQuery = ({StatsPeriod period, DateTime? date});

final AutoDisposeStateProvider<StatsQuery> statsQueryProvider =
    StateProvider.autoDispose(
      (ref) => (period: StatsPeriod.month, date: null),
    );

/// While another period loads, the previous numbers stay as the value.
final AutoDisposeFutureProvider<NetworkStats> networkStatsProvider =
    FutureProvider.autoDispose((ref) {
      final query = ref.watch(statsQueryProvider);
      return ref
          .watch(financeRepositoryProvider)
          .network(query.period, query.date);
    });

/// «Доход сегодня» next to any chosen period.
final AutoDisposeFutureProvider<NetworkStats> todayStatsProvider =
    FutureProvider.autoDispose(
      (ref) =>
          ref.watch(financeRepositoryProvider).network(StatsPeriod.day, null),
    );

/// A station and its month, `YYYY-MM`.
typedef MonthQuery = ({String stationId, String month});

final AutoDisposeFutureProviderFamily<StationMonth, MonthQuery>
stationMonthProvider = FutureProvider.autoDispose.family(
  (ref, query) =>
      ref.watch(financeRepositoryProvider).month(query.stationId, query.month),
);

final AutoDisposeFutureProvider<List<PayoutPartner>> payoutPartnersProvider =
    FutureProvider.autoDispose(
      (ref) => ref.watch(financeRepositoryProvider).partners(),
    );

/// Debt and payouts by partner id: the list row and the panel share them.
final AutoDisposeFutureProviderFamily<PartnerPayouts, String>
partnerPayoutsProvider = FutureProvider.autoDispose.family(
  (ref, id) => ref.watch(financeRepositoryProvider).payouts(id),
);

final AutoDisposeFutureProviderFamily<PartnerRequisites, String>
partnerRequisitesProvider = FutureProvider.autoDispose.family(
  (ref, id) => ref.watch(financeRepositoryProvider).requisites(id),
);
