import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/widgets/period_bar.dart';
import 'package:zeus_admin/features/finance/presentation/finance_controller.dart';

/// The period of the whole section.
class FinanceToolbar extends ConsumerWidget {
  const FinanceToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(networkStatsProvider);
    // After an error the kept value is of another period.
    final stats = async.hasError ? null : async.valueOrNull;
    return PeriodBar(
      query: ref.watch(statsQueryProvider),
      shown: stats == null ? null : (from: stats.from, to: stats.to),
      onChanged: (q) => ref.read(statsQueryProvider.notifier).state = q,
    );
  }
}
