import 'package:flutter/material.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// The station's answer to a command; [accepted] — it agreed.
String outcomeText(
  AppLocalizations l,
  String number,
  StationOutcome o, {
  required String accepted,
}) => switch (o.result) {
  CommandResult.accepted => accepted,
  CommandResult.rejected => l.resetRejected(number, o.reason ?? '—'),
  CommandResult.failed => l.resetFailed(number),
};

extension ConnectorStatusText on ConnectorStatus {
  String label(AppLocalizations l) => switch (this) {
    ConnectorStatus.available => l.connAvailable,
    ConnectorStatus.occupied => l.connOccupied,
    ConnectorStatus.charging => l.connCharging,
    ConnectorStatus.faulted => l.connFaulted,
    ConnectorStatus.unavailable => l.connUnavailable,
    ConnectorStatus.offline => l.connOffline,
  };

  ZeusStatusTone get tone => switch (this) {
    ConnectorStatus.available => ZeusStatusTone.online,
    ConnectorStatus.charging => ZeusStatusTone.charging,
    ConnectorStatus.faulted => ZeusStatusTone.error,
    ConnectorStatus.occupied ||
    ConnectorStatus.unavailable ||
    ConnectorStatus.offline => ZeusStatusTone.offline,
  };
}

/// «ZEUS #24 не на связи» (415:25864) without «Проверить связь» (no such
/// command) and the last-data time (not in the contract).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.number, super.key});

  final String number;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        border: Border.all(color: ZeusColors.statusError, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        spacing: 16,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0x1FD64545),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ZeusIcon(
              ZeusIcons.danger,
              size: 26,
              color: ZeusColors.statusError,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(l.offlineTitle(number), style: ZeusTextStyles.heading3),
                Text(
                  l.offlineText,
                  style: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
