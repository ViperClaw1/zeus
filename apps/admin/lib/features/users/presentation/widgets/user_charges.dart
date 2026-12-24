import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/stations_by_id.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/features/users/presentation/widgets/refund_dialog.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «История зарядок» (646:22184): 20 rows, then «Показать ещё».
class UserChargesCard extends ConsumerStatefulWidget {
  const UserChargesCard({
    required this.userId,
    required this.active,
    super.key,
  });

  final String userId;

  /// The running charge: its row follows the card, not the loaded page.
  final UserCharge? active;

  @override
  ConsumerState<UserChargesCard> createState() => _UserChargesCardState();
}

class _UserChargesCardState extends ConsumerState<UserChargesCard> {
  bool _loading = false;

  Future<void> _more() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      await ref.read(userChargesProvider(widget.userId).notifier).loadMore();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
    if (mounted) setState(() => _loading = false);
  }

  Widget _list(AppLocalizations l, UserCharges charges) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Head(),
      for (final c in charges.items)
        _Row(
          userId: widget.userId,
          charge: c.id == widget.active?.id ? widget.active! : c,
        ),
      if (charges.next != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Align(
            child: ZeusAdminButton(
              label: l.showMore,
              type: ZeusAdminButtonType.secondary,
              onPressed: _loading ? null : _more,
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final provider = userChargesProvider(widget.userId);
    return AdminCard(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(l.chargesTitle, style: ZeusTextStyles.heading3),
            switch (ref.watch(provider)) {
              AsyncValue(valueOrNull: final charges?)
                  when charges.items.isEmpty =>
                Text(
                  l.chargesEmpty,
                  style: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              AsyncValue(valueOrNull: final charges?) => _list(l, charges),
              AsyncError(:final error) => ErrorView(
                message: AppFailure.from(error).message(l),
                retryLabel: l.retry,
                onRetry: () => ref.invalidate(provider),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ],
        ),
      ),
    );
  }
}

/// Date, station, connector, energy, time, status, amount; the refund button.
Widget _cells(List<Widget> cells, {Widget action = const SizedBox()}) => Row(
  children: [
    for (final (i, flex) in const [17, 14, 14, 14, 11, 18, 12].indexed)
      Expanded(
        flex: flex,
        child: Align(
          alignment: i == 6 ? Alignment.centerRight : Alignment.centerLeft,
          child: cells[i],
        ),
      ),
    SizedBox(
      width: 44,
      child: Align(alignment: Alignment.centerRight, child: action),
    ),
  ],
);

class _Head extends StatelessWidget {
  const _Head();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: _cells([
        for (final label in [
          l.colDate,
          l.colStation,
          l.colConnector,
          l.colEnergy,
          l.colTime,
          l.colStatus,
          l.colAmount,
        ])
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ZeusTextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: ZeusColors.textSecondary,
            ),
          ),
      ]),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.userId, required this.charge});

  final String userId;
  final UserCharge charge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = charge;
    final station = ref.watch(stationsByIdProvider)[c.stationId];
    final plug = station?.connector(c.connectorId);
    final end = c.endedAt ?? almatyTime(DateTime.now());
    final (status, tone) = switch (c.state) {
      ChargeState.active => (l.chargeActive, ZeusStatusTone.charging),
      ChargeState.completed => (l.chargeCompleted, ZeusStatusTone.online),
      ChargeState.interrupted => (l.chargeInterrupted, ZeusStatusTone.error),
    };
    Text plain(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.body,
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
      ),
      child: _cells(
        [
          Tooltip(
            message: l.dayDate(c.startedAt),
            child: plain(DateFormat('dd.MM · HH:mm').format(c.startedAt)),
          ),
          Tooltip(
            message: station?.address ?? '',
            child: plain(station?.number ?? '—'),
          ),
          plain(
            plug == null ? '—' : [plug.type.label, ?plug.number].join(' · '),
          ),
          plain(l.energy(c.energyWh)),
          plain(l.chargeMinutes(end.difference(c.startedAt).inMinutes)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ZeusStatusChip(label: status, tone: tone),
          ),
          _Amount(charge: c),
        ],
        action: c.refundable > 0
            ? _RefundButton(userId: userId, charge: c)
            : const SizedBox(),
      ),
    );
  }
}

/// The cost and, under it, what was refunded.
class _Amount extends StatelessWidget {
  const _Amount({required this.charge});

  final UserCharge charge;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          formatTenge(charge.cost),
          maxLines: 1,
          style: ZeusTextStyles.label.copyWith(color: ZeusColors.actionLink),
        ),
        if (charge.refunded > 0)
          Text(
            l.refundedAmount(formatTenge(charge.refunded)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

/// «Вернуть на баланс» — while something of the cost is left to refund.
class _RefundButton extends StatelessWidget {
  const _RefundButton({required this.userId, required this.charge});

  final String userId;
  final UserCharge charge;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).refundAction,
    onPressed: () => RefundDialog.show(context, userId, charge),
    icon: const ZeusIcon(
      ZeusIcons.walletMoney,
      size: 18,
      color: ZeusColors.textSecondary,
    ),
  );
}
