import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/row_card.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_charge.dart';
import 'package:zeus_admin/features/stations/presentation/station_controller.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Narrower than this the rows become cards.
const _tableMinWidth = 760.0;

/// «Сессии зарядки» (655:17592): 20 rows, then «Показать ещё». The client
/// opens their card. No Excel (not in the contract).
class StationChargesCard extends ConsumerStatefulWidget {
  const StationChargesCard({required this.station, super.key});

  final AdminStation station;

  @override
  ConsumerState<StationChargesCard> createState() => _StationChargesState();
}

class _StationChargesState extends ConsumerState<StationChargesCard> {
  bool _loading = false;

  Future<void> _more() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      await ref
          .read(stationChargesProvider(widget.station.id).notifier)
          .loadMore();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
    if (mounted) setState(() => _loading = false);
  }

  Widget _list(AppLocalizations l, StationCharges charges) => LayoutBuilder(
    builder: (context, box) {
      final cards = box.maxWidth < _tableMinWidth;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!cards) const _Head(),
          for (final c in charges.items)
            _Row(item: c, station: widget.station, asCard: cards),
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
    },
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final provider = stationChargesProvider(widget.station.id);
    return AdminCard(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.stationChargesTitle, style: ZeusTextStyles.heading3),
                Text(
                  l.stationChargesText,
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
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

/// Start, end, time, connector, energy, client, amount.
Widget _cells(List<Widget> cells) => Row(
  children: [
    for (final (i, flex) in const [12, 13, 12, 16, 13, 20, 12].indexed)
      Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Align(
            alignment: i == 6 ? Alignment.centerRight : Alignment.centerLeft,
            child: cells[i],
          ),
        ),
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
          l.colStart,
          l.colEnd,
          l.kpiChargeTime,
          l.colConnector,
          l.colEnergy,
          l.colClient,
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

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.station, required this.asCard});

  final StationCharge item;
  final AdminStation station;
  final bool asCard;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = item.charge;
    final plug = station.connector(c.connectorId);
    final ended = c.endedAt;
    final time = DateFormat('HH:mm');
    Text plain(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.body,
    );
    final start = Tooltip(
      message: l.dayDate(c.startedAt),
      child: plain(DateFormat('dd.MM · HH:mm').format(c.startedAt)),
    );
    final end = c.state == ChargeState.active || ended == null
        ? ZeusStatusChip(label: l.chargeActive, tone: ZeusStatusTone.charging)
        : plain(time.format(ended));
    final minutes = (ended ?? almatyTime(DateTime.now()))
        .difference(c.startedAt)
        .inMinutes;
    final cells = [
      start,
      FittedBox(fit: BoxFit.scaleDown, child: end),
      plain(l.chargeMinutes(minutes)),
      plain(
        plug == null ? '—' : '${plug.type.label} · ${l.powerKw(plug.powerKw)}',
      ),
      plain(l.energy(c.energyWh)),
      _Client(client: item.client),
      Text(
        formatTenge(c.cost),
        maxLines: 1,
        style: ZeusTextStyles.label.copyWith(color: ZeusColors.actionLink),
      ),
    ];
    if (asCard) {
      return RowCard(
        title: start,
        badge: end,
        lines: [
          (l.kpiChargeTime, cells[2]),
          (l.colConnector, cells[3]),
          (l.colEnergy, cells[4]),
          (l.colClient, cells[5]),
          (l.colAmount, cells[6]),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
      ),
      child: _cells(cells),
    );
  }
}

/// Opens the client's card; a deleted account — grey text.
class _Client extends StatelessWidget {
  const _Client({required this.client});

  final ChargeClient? client;

  @override
  Widget build(BuildContext context) {
    final c = client;
    if (c == null) {
      return Text(
        AppLocalizations.of(context).clientDeleted,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ZeusTextStyles.body.copyWith(color: ZeusColors.textSecondary),
      );
    }
    return InkWell(
      onTap: () => context.go('${AdminSection.users.path}/${c.id}'),
      borderRadius: BorderRadius.circular(6),
      child: Text(
        c.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ZeusTextStyles.body.copyWith(color: ZeusColors.actionLink),
      ),
    );
  }
}
