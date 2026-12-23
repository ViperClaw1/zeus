import 'package:flutter/material.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/app/widgets/row_card.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/partner_cabinet/domain/partner_cabinet.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// `2026-11` → `11.2026`.
String monthLabel(String month) {
  final [year, mm] = month.split('-');
  return '$mm.$year';
}

/// The cyan banner of 27: what the partner sees and what the numbers are.
class CabinetNote extends StatelessWidget {
  const CabinetNote({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: ZeusColors.brandCyan.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      spacing: 12,
      children: [
        const ZeusIcon(ZeusIcons.infoCircle),
        Expanded(
          child: Text(
            AppLocalizations.of(context).cabinetNote,
            style: ZeusTextStyles.body,
          ),
        ),
      ],
    ),
  );
}

/// «Мои станции»: status and the period's numbers of each.
class CabinetStationsCard extends StatelessWidget {
  const CabinetStationsCard({required this.stations, super.key});

  final List<CabinetStation> stations;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdminCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(l.cabinetStations, style: ZeusTextStyles.heading3),
            if (stations.isEmpty)
              ZeusEmptyState(
                icon: ZeusIcons.flash,
                title: l.cabinetNoStations,
                message: l.cabinetNote,
              ),
            for (final s in stations)
              RowCard(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.number, style: ZeusTextStyles.label),
                    Text(
                      s.address,
                      style: ZeusTextStyles.caption.copyWith(
                        color: ZeusColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                badge: _State(station: s),
                dimmed: !s.enabled,
                lines: [
                  (l.kpiSessions, Text('${s.sessions}')),
                  (l.colEnergy, Text(l.energy(s.energyWh))),
                  (l.colIncome, Text(formatTenge(s.revenue))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _State extends StatelessWidget {
  const _State({required this.station});

  final CabinetStation station;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (label, tone) = switch (station) {
      CabinetStation(enabled: false) => (
        l.stateDisabled,
        ZeusStatusTone.offline,
      ),
      CabinetStation(online: false) => (l.stateOffline, ZeusStatusTone.offline),
      _ => (l.stateOnline, ZeusStatusTone.online),
    };
    return ZeusStatusChip(label: label, tone: tone);
  }
}

/// «К выплате» and «История выплат», newest first.
class CabinetPayoutsCard extends StatelessWidget {
  const CabinetPayoutsCard({required this.payouts, super.key});

  final List<Payout> payouts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdminCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(l.payoutsHistory, style: ZeusTextStyles.heading3),
            if (payouts.isEmpty)
              Text(
                l.payoutsEmpty,
                style: ZeusTextStyles.body.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            for (final p in payouts)
              ValueLine(
                l.payoutLine(l.dayDate(p.paidOn), p.reference),
                formatTenge(p.amount, withTiyn: true),
              ),
          ],
        ),
      ),
    );
  }
}
