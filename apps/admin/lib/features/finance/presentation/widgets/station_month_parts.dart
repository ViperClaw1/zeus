import 'package:flutter/material.dart';
import 'package:zeus_admin/features/finance/domain/station_month.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/opex_form.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

String _money(int tiyn) => formatTenge(tiyn, withTiyn: true);

/// «ZEUS #24», the address and «Закрыть».
class MonthHeader extends StatelessWidget {
  const MonthHeader({required this.number, required this.address, super.key});

  final int number;
  final String address;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ZEUS #$number', style: ZeusTextStyles.heading1),
            Text(
              address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      ZeusAdminIconButton(
        icon: ZeusIcons.closeCircle,
        tooltip: AppLocalizations.of(context).close,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

/// ← Ноябрь 2026 →; months ahead of [current] are closed. [onMonth] null —
/// busy.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    required this.month,
    required this.current,
    required this.onMonth,
    super.key,
  });

  final DateTime month;
  final DateTime current;
  final ValueChanged<DateTime>? onMonth;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final go = onMonth;
    return Row(
      children: [
        ZeusAdminIconButton(
          icon: ZeusIcons.arrowLeft,
          tooltip: l.prevMonth,
          onPressed: go == null ? null : () => go(previousMonth(month)),
        ),
        Expanded(
          child: Text(
            l.monthTitle(month),
            textAlign: TextAlign.center,
            style: ZeusTextStyles.heading3,
          ),
        ),
        ZeusAdminIconButton(
          icon: ZeusIcons.arrowRight,
          tooltip: l.nextMonth,
          onPressed: go == null || !month.isBefore(current)
              ? null
              : () => go(nextMonth(month)),
        ),
      ],
    );
  }
}

/// Status, revenue, opex with its form while the month is open, and how the
/// share comes out. [onAdd] and [onDelete] null — busy.
class MonthBody extends StatelessWidget {
  const MonthBody({
    required this.data,
    required this.onAdd,
    required this.onDelete,
    super.key,
  });

  final StationMonth data;
  final Future<bool> Function(String item, int amount)? onAdd;
  final ValueChanged<OpexItem>? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = data;
    final closedAt = m.closedAt;
    final rate = m.rateBp;
    return ListView(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ZeusStatusChip(
            label: closedAt == null
                ? l.monthOpen
                : l.monthClosedAt(l.dayDate(closedAt)),
            tone: closedAt == null
                ? ZeusStatusTone.charging
                : ZeusStatusTone.online,
          ),
        ),
        const SizedBox(height: 12),
        _Line(l.monthRevenue, _money(m.revenue)),
        const SizedBox(height: 18),
        Text(l.opexTitle, style: ZeusTextStyles.heading3),
        const SizedBox(height: 8),
        if (m.opex.isEmpty)
          Text(
            l.opexEmpty,
            style: ZeusTextStyles.body.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        for (final o in m.opex)
          _OpexTile(
            item: o,
            deletable: closedAt == null,
            onDelete: onDelete == null ? null : () => onDelete!(o),
          ),
        if (closedAt == null) ...[
          const SizedBox(height: 12),
          OpexForm(onAdd: onAdd),
        ],
        const SizedBox(height: 12),
        _Line(l.opexTotal, _money(m.opexTotal)),
        const SizedBox(height: 18),
        if (rate != null) ...[
          Text(l.partnerShare, style: ZeusTextStyles.heading3),
          _Line(l.shareBase, _money(m.shareBase)),
          _Line(l.partnerRate, l.rate(rate)),
          _Line(
            closedAt == null ? l.shareToAccrue : l.shareAccrued,
            _money(m.share),
            strong: true,
          ),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            label,
            style: strong
                ? ZeusTextStyles.label
                : ZeusTextStyles.body.copyWith(color: ZeusColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: strong ? ZeusTextStyles.heading3 : ZeusTextStyles.bodyMedium,
        ),
      ],
    ),
  );
}

class _OpexTile extends StatelessWidget {
  const _OpexTile({
    required this.item,
    required this.deletable,
    required this.onDelete,
  });

  final OpexItem item;
  final bool deletable;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    constraints: const BoxConstraints(minHeight: 54),
    decoration: BoxDecoration(
      color: ZeusColors.surfaceInput,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      spacing: 12,
      children: [
        Expanded(child: Text(item.item, style: ZeusTextStyles.body)),
        Text(_money(item.amount), style: ZeusTextStyles.label),
        if (deletable)
          ZeusAdminIconButton(
            icon: ZeusIcons.trash,
            tooltip: AppLocalizations.of(context).opexDelete,
            onPressed: onDelete,
          ),
      ],
    ),
  );
}
