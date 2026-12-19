import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/domain/station_month.dart';
import 'package:zeus_admin/features/finance/presentation/finance_controller.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/drawer_parts.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/station_month_parts.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// A station's month: opex by item, the partner's share, «Закрыть месяц»
/// (partner-mode.md). Not in Figma; looks like the station quick view.
class StationMonthDrawer extends ConsumerStatefulWidget {
  const StationMonthDrawer({
    required this.station,
    required this.month,
    super.key,
  });

  final StationIncome station;

  /// The month to open with.
  final DateTime month;

  static Future<void> show(
    BuildContext context,
    StationIncome station,
    DateTime month,
  ) => ZeusAdminDrawer.show(
    context,
    width: 560,
    child: StationMonthDrawer(station: station, month: month),
  );

  @override
  ConsumerState<StationMonthDrawer> createState() => _StationMonthDrawerState();
}

class _StationMonthDrawerState extends ConsumerState<StationMonthDrawer> {
  late DateTime _month = widget.month;
  bool _busy = false;
  AppFailure? _failure;

  String get _id => widget.station.id;
  AutoDisposeFutureProvider<StationMonth> get _provider =>
      stationMonthProvider((stationId: _id, month: monthKey(_month)));

  /// The month as the server has it now; null — not loaded (the screen shows
  /// the error) or the drawer is closed.
  Future<StationMonth?> _reload() async {
    try {
      final fresh = await ref.refresh(_provider.future);
      return mounted ? fresh : null;
    } on AppFailure {
      return null;
    }
  }

  /// Runs [action] and re-reads the month even after a failure: a request cut
  /// by the network may have been saved, and adding it again would count twice.
  Future<bool> _run(Future<void> Function(FinanceRepository) action) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    AppFailure? failure;
    try {
      await action(ref.read(financeRepositoryProvider));
    } on AppFailure catch (f) {
      failure = f;
    }
    if (!mounted) return false;
    await _reload();
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _failure = failure;
    });
    return failure == null;
  }

  Future<void> _delete(OpexItem o) async {
    final l = AppLocalizations.of(context);
    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.trash,
      title: l.opexDeleteTitle,
      message: '${o.item} · ${formatTenge(o.amount, withTiyn: true)}',
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    await _run((r) => r.deleteOpex(_id, monthKey(_month), o.id));
  }

  /// Closing can't be undone: the confirm shows the share by fresh numbers.
  Future<void> _close() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _failure = null;
    });
    final m = await _reload();
    if (!mounted) return;
    setState(() => _busy = false);
    if (m == null ||
        m.closedAt != null ||
        m.closeBlock(_month, almatyTime(DateTime.now())) != null) {
      return; // the panel now shows why
    }
    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.shieldTick,
      title: l.closeMonthTitle(l.monthTitle(_month)),
      message: l.closeMonthText(
        'ZEUS #${widget.station.number}',
        formatTenge(m.share, withTiyn: true),
      ),
      confirmLabel: l.closeMonth,
      cancelLabel: l.cancel,
    );
    if (!confirmed || !mounted) return;
    await _run((r) => r.closeMonth(_id, monthKey(_month)));
    // The share joins the debt to the partner.
    if (mounted) ref.invalidate(partnerPayoutsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(_provider);
    final data = async.valueOrNull;
    final error = async.isLoading ? null : async.error;
    final failure = _failure;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          FinanceHeader(
            title: 'ZEUS #${widget.station.number}',
            subtitle: widget.station.address,
          ),
          MonthSwitcher(
            month: _month,
            current: monthOf(almatyTime(DateTime.now())),
            onMonth: _busy
                ? null
                : (m) => setState(() {
                    _month = m;
                    _failure = null;
                  }),
          ),
          Expanded(
            child: error != null
                ? ErrorView(
                    message: AppFailure.from(error).message(l),
                    retryLabel: l.retry,
                    onRetry: () => ref.invalidate(_provider),
                  )
                : data == null
                ? const Center(child: CircularProgressIndicator())
                : MonthBody(
                    // Another month — an empty form.
                    key: ValueKey(_month),
                    data: data,
                    onAdd: _busy
                        ? null
                        : (item, amount) => _run(
                            (r) =>
                                r.addOpex(_id, monthKey(_month), item, amount),
                          ),
                    onDelete: _busy ? null : _delete,
                  ),
          ),
          if (failure != null)
            Text(
              failure.message(l),
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.statusError,
              ),
            ),
          if (error == null && data != null && data.closedAt == null)
            _CloseFooter(
              block: data.closeBlock(_month, almatyTime(DateTime.now())),
              onClose: _busy ? null : _close,
            ),
        ],
      ),
    );
  }
}

/// «Закрыть месяц» or why it can't be closed yet.
class _CloseFooter extends StatelessWidget {
  const _CloseFooter({required this.block, required this.onClose});

  final CloseBlock? block;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final why = switch (block) {
      CloseBlock.zeusStation => l.closeBlockZeus,
      CloseBlock.monthRunning => l.closeBlockRunning,
      CloseBlock.noOpex => l.closeBlockNoOpex,
      null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (why != null)
          Text(
            why,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        if (block != CloseBlock.zeusStation)
          ZeusAdminButton(
            label: l.closeMonth,
            onPressed: block == null ? onClose : null,
          ),
      ],
    );
  }
}
