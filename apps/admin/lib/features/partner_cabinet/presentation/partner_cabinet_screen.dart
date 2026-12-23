import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/features/partner_cabinet/domain/partner_cabinet.dart';
import 'package:zeus_admin/features/partner_cabinet/presentation/partner_cabinet_controller.dart';
import 'package:zeus_admin/features/partner_cabinet/presentation/widgets/cabinet_parts.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «27 Кабинет партнёра» (415:26314), read by the admin: what the partner
/// sees on the home — the summary, the stations for the period, the payouts.
/// No LED (not for partners), Excel report or daily share chart (the share
/// exists only for closed months).
class PartnerCabinetScreen extends ConsumerWidget {
  const PartnerCabinetScreen({required this.partnerId, super.key});

  final String partnerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cabinet = ref.watch(partnerCabinetProvider(partnerId));
    return AdminPage(
      header: [
        _Toolbar(partnerId: partnerId),
        const SizedBox(height: 16),
        const CabinetNote(),
        const SizedBox(height: 20),
      ],
      body: switch (cabinet) {
        AsyncError(:final error) => AdminCard(
          child: ErrorView(
            message: AppFailure.from(error).message(l),
            retryLabel: l.retry,
            onRetry: () => ref.invalidate(partnerCabinetProvider(partnerId)),
          ),
        ),
        // A new period keeps the old numbers until the new ones come.
        AsyncValue(valueOrNull: final c?) => _Body(cabinet: c),
        _ => const AdminCard(child: Center(child: CircularProgressIndicator())),
      },
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.partnerId});

  final String partnerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final period = ref.watch(cabinetPeriodProvider);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ZeusAdminIconButton(
          icon: ZeusIcons.arrowLeft,
          tooltip: l.backToUser,
          onPressed: () => context.go('${AdminSection.users.path}/$partnerId'),
        ),
        Text(l.partnerCabinet, style: ZeusTextStyles.heading3),
        for (final p in CabinetPeriod.values)
          ZeusTabChip(
            label: l.periodName(p.name),
            selected: p == period,
            onTap: () => ref.read(cabinetPeriodProvider.notifier).state = p,
          ),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.cabinet});

  final PartnerCabinet cabinet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = cabinet.summary;
    final period = ref.watch(cabinetPeriodProvider).name;
    final month = s.closedMonth;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        TileGrid(
          tiles: [
            ZeusKpiTile(
              value: '${s.total}',
              label: l.navStations,
              icon: ZeusIcons.flash,
              trend: l.cabinetOnline(s.online),
            ),
            ZeusKpiTile(
              value: formatTenge(s.revenue),
              label: l.kpiRevenue(period),
              icon: ZeusIcons.walletMoney,
              trend: l.sessionsCount(s.sessions),
            ),
            ZeusKpiTile(
              value: month == null ? '—' : formatTenge(s.partnerShare),
              label: month == null
                  ? l.cabinetNoShare
                  : l.cabinetShare(monthLabel(month)),
              icon: ZeusIcons.chart,
            ),
            ZeusKpiTile(
              value: formatTenge(s.owed),
              label: l.owed,
              icon: ZeusIcons.moneySend,
            ),
            ZeusKpiTile(
              value: l.energy(s.energyWh),
              label: l.kpiEnergy,
              icon: ZeusIcons.electricity,
            ),
          ],
        ),
        SideColumn(
          width: 360,
          main: [CabinetStationsCard(stations: cabinet.stations)],
          side: [CabinetPayoutsCard(payouts: cabinet.payouts)],
        ),
      ],
    );
    return Adaptive.isDesktop(context)
        ? SingleChildScrollView(child: content)
        : content;
  }
}
