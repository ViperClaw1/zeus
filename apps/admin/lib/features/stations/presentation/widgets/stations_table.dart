import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/widgets/row_card.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/enabled_switch.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/reset_button.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_quick_view.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Column flex weights; actions take a fixed width on the right.
const _flex = [22, 19, 11, 9, 14, 15];

/// Narrower than this the rows become [StationCard]s.
const stationsTableMinWidth = 900.0;
const _actionsWidth = 216.0;
const _switchWidth = 70.0;

extension StationStateText on StationState {
  String label(AppLocalizations l) => switch (this) {
    StationState.online => l.stateOnline,
    StationState.charging => l.stateCharging,
    StationState.offline => l.stateOffline,
    StationState.error => l.stateError,
    StationState.disabled => l.stateDisabled,
  };

  ZeusStatusTone get tone => switch (this) {
    StationState.online => ZeusStatusTone.online,
    StationState.charging => ZeusStatusTone.charging,
    StationState.offline || StationState.disabled => ZeusStatusTone.offline,
    StationState.error => ZeusStatusTone.error,
  };
}

/// [dimmed] — a disabled station: data cells fade, «Вкл» and actions don't.
Widget _cells(
  List<Widget> cells,
  Widget toggle,
  Widget actions, {
  bool dimmed = false,
}) => Row(
  children: [
    for (final (i, cell) in cells.indexed)
      Expanded(
        flex: _flex[i],
        child: Opacity(
          opacity: dimmed ? 0.5 : 1,
          child: Align(alignment: Alignment.centerLeft, child: cell),
        ),
      ),
    SizedBox(
      width: _switchWidth,
      child: Align(alignment: Alignment.centerLeft, child: toggle),
    ),
    SizedBox(
      width: _actionsWidth,
      // Scales down rather than overflow on a narrow window.
      child: Align(
        alignment: Alignment.centerRight,
        child: FittedBox(fit: BoxFit.scaleDown, child: actions),
      ),
    ),
  ],
);

/// Grey header row (655:17113).
class StationsHeadRow extends StatelessWidget {
  const StationsHeadRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = ZeusTextStyles.caption.copyWith(
      fontWeight: FontWeight.w500,
      color: ZeusColors.textSecondary,
    );
    Text head(String text) => Text(text, style: style);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(12),
      ),
      child: _cells(
        [
          head(l.colStation),
          head(l.colStatus),
          head(l.colConnectors),
          head(l.colPower),
          head(l.colTariff),
          head(l.colOwner),
        ],
        head(l.colEnabled),
        head(l.colActions),
      ),
    );
  }
}

/// A station row (655:17132): number and address, status, free/total
/// connectors, power, tariff, owner, «Перезагрузить» and the quick view; a tap opens
/// the station.
class StationRow extends StatelessWidget {
  const StationRow({required this.station, super.key});

  final AdminStation station;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    Text plain(String text) => Text(text, style: ZeusTextStyles.body);
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
      ),
      child: _cells(
        [
          _Title(number: s.number, address: s.address ?? s.name),
          ZeusStatusChip(label: s.state.label(l), tone: s.state.tone),
          Text(
            '${s.live.availableConnectors} / ${s.live.totalConnectors}',
            style: ZeusTextStyles.bodyMedium,
          ),
          plain(l.powerKw(s.maxPowerKw)),
          plain(l.tariffPerKwh(formatTenge(s.pricePerKwh, withTiyn: true))),
          Text(
            s.partnerId == null ? 'ZEUS' : s.partnerName ?? l.ownerPartner,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ZeusTextStyles.body,
          ),
        ],
        EnabledSwitch(station: s),
        dimmed: !s.live.enabled,
        Row(
          spacing: 8,
          children: [
            ResetButton(station: s),
            ZeusAdminIconButton(
              icon: ZeusIcons.eye,
              tooltip: l.quickView,
              onPressed: () => StationQuickView.show(context, s.id),
            ),
          ],
        ),
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => context.go('${AdminSection.stations.path}/${s.id}'),
        child: row,
      ),
    );
  }
}

/// A station row as a card, for a narrow window: the same data and actions.
class StationCard extends StatelessWidget {
  const StationCard({required this.station, super.key});

  final AdminStation station;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    Text plain(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.body,
    );
    return RowCard(
      title: _Title(number: s.number, address: s.address ?? s.name),
      badge: ZeusStatusChip(label: s.state.label(l), tone: s.state.tone),
      dimmed: !s.live.enabled,
      onTap: () => context.go('${AdminSection.stations.path}/${s.id}'),
      lines: [
        (
          l.colConnectors,
          plain('${s.live.availableConnectors} / ${s.live.totalConnectors}'),
        ),
        (l.colPower, plain(l.powerKw(s.maxPowerKw))),
        (
          l.colTariff,
          plain(l.tariffPerKwh(formatTenge(s.pricePerKwh, withTiyn: true))),
        ),
        (
          l.colOwner,
          plain(s.partnerId == null ? 'ZEUS' : s.partnerName ?? l.ownerPartner),
        ),
        (l.colEnabled, EnabledSwitch(station: s)),
      ],
      actions: [
        ResetButton(station: s),
        ZeusAdminIconButton(
          icon: ZeusIcons.eye,
          tooltip: l.quickView,
          onPressed: () => StationQuickView.show(context, s.id),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.number, required this.address});

  final String number;
  final String address;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ZeusColors.textPrimary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const ZeusIcon(
          ZeusIcons.flash,
          size: 18,
          color: ZeusColors.brandCyan,
        ),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(number, style: ZeusTextStyles.label),
            Text(
              address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
