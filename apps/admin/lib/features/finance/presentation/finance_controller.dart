import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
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
