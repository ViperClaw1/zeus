import 'package:flutter/material.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Connectors two per row (Figma «Connector grid», 217:4932). Only a free one
/// is tappable; [selected] is dark with a check.
class ConnectorGrid extends StatelessWidget {
  const ConnectorGrid({
    required this.connectors,
    required this.selected,
    required this.onPick,
    super.key,
  });

  final List<StationConnector> connectors;
  final StationConnector? selected;
  final ValueChanged<StationConnector> onPick;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in connectors)
          SizedBox(
            width: (box.maxWidth - 10) / 2,
            child: ConnectorTile(
              connector: c,
              selected: c.id == selected?.id,
              onTap: c.isAvailable ? () => onPick(c) : null,
            ),
          ),
      ],
    ),
  );
}

class ConnectorTile extends StatelessWidget {
  const ConnectorTile({
    required this.connector,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final StationConnector connector;
  final bool selected;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(21));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final free = connector.isAvailable;
    final status = switch (connector.status) {
      ConnectorStatus.available => l10n.connectorFree,
      ConnectorStatus.occupied ||
      ConnectorStatus.charging => l10n.connectorBusy,
      // One «недоступно» for faults and lost link (docs/design.md, q. 10).
      ConnectorStatus.faulted ||
      ConnectorStatus.unavailable ||
      ConnectorStatus.offline => l10n.connectorUnavailable,
    };
    return Opacity(
      opacity: free ? 1 : 0.6,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: Color(0x0D000000),
              offset: Offset(0, 13),
              blurRadius: 45,
            ),
          ],
        ),
        child: Material(
          color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
          borderRadius: _radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: _radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ZeusIcon(
                        ZeusIcons.plug,
                        size: 28,
                        color: selected ? ZeusColors.brandCyan : null,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          status,
                          style: free
                              ? ZeusTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: ZeusColors.brandCyan,
                                )
                              : ZeusTextStyles.micro.copyWith(
                                  color: ZeusColors.textMuted,
                                ),
                        ),
                      ),
                      if (selected) const ZeusIcon(ZeusIcons.check, size: 18),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    connector.type.label,
                    style: ZeusTextStyles.label.copyWith(
                      color: selected
                          ? ZeusColors.surfaceCard
                          : ZeusColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
