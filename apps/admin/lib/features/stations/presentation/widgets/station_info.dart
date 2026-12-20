import 'package:flutter/material.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';

/// «Информация о станции»; model, firmware and opening hours are not in the
/// contract.
class StationInfo extends StatelessWidget {
  const StationInfo({required this.station, super.key});

  final AdminStation station;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    final rate = s.partnerRateBp;
    return TitledCard(
      title: l.stationInfoTitle,
      child: Column(
        children: [
          ValueLine(l.stationName, s.name),
          ValueLine(l.stationAddress, s.address ?? '—'),
          ValueLine(
            l.colOwner,
            s.partnerId == null ? 'ZEUS' : s.partnerName ?? l.ownerPartner,
          ),
          if (rate != null) ValueLine(l.partnerRate, l.rate(rate)),
          ValueLine(l.stationOcppId, s.ocppId),
          ValueLine(l.stationBarrier, switch (s.barrierPhones) {
            null => l.barrierNone,
            [] => l.barrierNoNumber,
            final phones => phones.map(formatPhone).join('\n'),
          }),
          if (s.idleFee)
            ValueLine(
              l.stationIdleFee,
              l.perMinute(formatTenge(s.idleFeePerMinute, withTiyn: true)),
            ),
        ],
      ),
    );
  }
}
