import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/file_saver.dart';
import 'package:zeus_admin/app/widgets/period_bar.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/presentation/finance_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

const _xlsx =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// The period of the whole section and «Экспорт в Excel» of the shown one.
class FinanceToolbar extends ConsumerStatefulWidget {
  const FinanceToolbar({super.key});

  @override
  ConsumerState<FinanceToolbar> createState() => _FinanceToolbarState();
}

class _FinanceToolbarState extends ConsumerState<FinanceToolbar> {
  bool _busy = false;

  /// [to] is exclusive; the report takes both days inclusive.
  Future<void> _export(DateTime from, DateTime to) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final last = to.subtract(const Duration(days: 1));
    setState(() => _busy = true);
    try {
      final bytes = await ref
          .read(financeRepositoryProvider)
          .report(from, last);
      String day(DateTime d) => d.toIso8601String().substring(0, 10);
      ref.read(fileSaverProvider)(
        'zeus-report-${day(from)}-${day(last)}.xlsx',
        bytes,
        _xlsx,
      );
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(networkStatsProvider);
    // After an error the kept value is of another period.
    final stats = async.hasError ? null : async.valueOrNull;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PeriodBar(
          query: ref.watch(statsQueryProvider),
          shown: stats == null ? null : (from: stats.from, to: stats.to),
          onChanged: (q) => ref.read(statsQueryProvider.notifier).state = q,
        ),
        ZeusAdminButton(
          label: AppLocalizations.of(context).exportExcel,
          icon: ZeusIcons.documentDownload,
          type: ZeusAdminButtonType.secondary,
          onPressed: stats == null || _busy
              ? null
              : () => _export(stats.from, stats.to),
        ),
      ],
    );
  }
}
