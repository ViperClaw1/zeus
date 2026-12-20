import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/stations_by_id.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Заряжается сейчас» (646:22177). While it is on the screen the card is
/// read again every 10 s, about as often as a station reports.
class ActiveChargeBanner extends ConsumerStatefulWidget {
  const ActiveChargeBanner({
    required this.userId,
    required this.charge,
    super.key,
  });

  final String userId;
  final UserCharge charge;

  @override
  ConsumerState<ActiveChargeBanner> createState() => _ActiveChargeBannerState();
}

class _ActiveChargeBannerState extends ConsumerState<ActiveChargeBanner> {
  late final Timer _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(
      const Duration(seconds: 10),
      (_) => ref.invalidate(userCardProvider(widget.userId)),
    );
  }

  @override
  void dispose() {
    _poll.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = widget.charge;
    final station = ref.watch(stationsByIdProvider)[c.stationId];
    final plug = station?.connector(c.connectorId);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: ZeusColors.textPrimary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        spacing: 16,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0x2945E0FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ZeusIcon(
              ZeusIcons.flash,
              size: 24,
              color: ZeusColors.brandCyan,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  [
                    l.chargingNow,
                    ?station?.number,
                    if (plug?.number case final n?) l.connectorNumber(n),
                    ?plug?.type.label,
                  ].join(' · '),
                  style: ZeusTextStyles.label.copyWith(
                    color: ZeusColors.surfaceCard,
                  ),
                ),
                Text(
                  [
                    l.chargeSince(DateFormat('HH:mm').format(c.startedAt)),
                    l.energy(c.energyWh),
                    formatTenge(c.cost),
                    if (c.socPercent case final soc?) l.batteryPercent(soc),
                    ?station?.address,
                  ].join(' · '),
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textMuted,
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
