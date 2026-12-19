import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/widgets/session_parts.dart';
import 'package:zeus_mobile/app/widgets/start_charge_button.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

const _ink = Color(0xFF24282C);
const _grey = Color(0xFF64748B);

/// «Зарядка завершена» (Figma 217:5324): the receipt card, «Скачать чек
/// PDF» and «На главную». The rating and the comment from the mockup are not
/// built: no API for them (spec charging-session, Н6 PR 2).
class SessionSummary extends StatelessWidget {
  const SessionSummary({
    required this.session,
    required this.station,
    required this.onHome,
    super.key,
  });

  final ChargingSession session;

  /// null until the station list has loaded: the lines about it wait.
  final Station? station;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final receipt = session.receiptUrl;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const _Done(),
                  const SizedBox(height: 12),
                  Text(
                    l10n.sessionCompleted,
                    textAlign: TextAlign.center,
                    style: ZeusTextStyles.heading1.copyWith(color: _ink),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.summaryMotto,
                    textAlign: TextAlign.center,
                    style: ZeusTextStyles.caption.copyWith(
                      color: _grey,
                      height: 17 / 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (session.lowBalance) const LowBalanceBanner(),
                  _Receipt(session: session, station: station),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Webkassa issues the receipt after the end (Н7): until then the
          // button says it is on its way; history has it later too.
          ZeusButton(
            label: receipt == null ? l10n.receiptPending : l10n.receiptPdf,
            type: ZeusButtonType.light,
            trailing: receipt == null
                ? null
                : const ZeusIcon(
                    ZeusIcons.download,
                    size: 13,
                    color: ZeusColors.brandCyan,
                  ),
            onPressed: receipt == null
                ? null
                : () => launchUrl(
                    Uri.parse(receipt),
                    mode: LaunchMode.externalApplication,
                  ),
          ),
          const SizedBox(height: 12),
          if (session.lowBalance) ...[
            // The same connector: the cable may still be in the car.
            StartChargeButton(
              connectorId: session.connectorId,
              label: l10n.continueCharging,
            ),
            const SizedBox(height: 12),
          ],
          ZeusButton(
            label: l10n.toHome,
            trailing: const ZeusIcon(ZeusIcons.arrowRight),
            onPressed: () {
              onHome();
              context.go('/client');
            },
          ),
        ],
      ),
    );
  }
}

/// The glowing check in a dark circle (217:5338).
class _Done extends StatelessWidget {
  const _Done();

  @override
  Widget build(BuildContext context) => Container(
    width: 86,
    height: 86,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: const Color(0xFF0B0C0C),
      border: Border.all(color: ZeusColors.brandCyan, width: 0.685),
      boxShadow: const [
        BoxShadow(color: Color(0xFF59F0FF), blurRadius: 10.3),
      ],
    ),
    child: const ZeusIcon(ZeusIcons.check, size: 48.6),
  );
}

/// «ZEUS #04 · пр. Чуй, 148», «20 ноября · 14:32–14:56 · CCS2», energy,
/// time, payment and the total (217:5344).
class _Receipt extends StatelessWidget {
  const _Receipt({required this.session, required this.station});

  final ChargingSession session;
  final Station? station;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final s = session;
    final start = s.startedAt.toLocal();
    final end = (s.endedAt ?? s.startedAt).toLocal();
    final hm = DateFormat('HH:mm', locale);
    final type = station?.connectors
        .where((c) => c.id == s.connectorId)
        .firstOrNull
        ?.type
        .label;
    final where = [?station?.number, ?station?.address].join(' · ');
    final when = [
      DateFormat('d MMMM', locale).format(start),
      '${hm.format(start)}–${hm.format(end)}',
      ?type,
    ].join(' · ');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (where.isNotEmpty) ...[
            Text(
              where,
              style: ZeusTextStyles.label.copyWith(
                fontSize: 13,
                height: 18 / 13,
                color: _ink,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            when,
            style: ZeusTextStyles.captionSmall.copyWith(
              height: 15 / 11,
              color: _grey,
            ),
          ),
          const SizedBox(height: 10),
          _Line(
            l10n.summaryEnergy,
            l10n.energyKwh((s.energyWh / 1000).toStringAsFixed(1)),
          ),
          const SizedBox(height: 10),
          _Line(
            l10n.summaryTime,
            l10n.minutesValue(s.elapsed(DateTime.now()).inMinutes),
          ),
          const SizedBox(height: 10),
          _Line(l10n.summaryPayment, l10n.summaryWallet),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.summaryTotal,
                  style: ZeusTextStyles.label.copyWith(
                    fontSize: 16,
                    height: 22 / 16,
                    color: _ink,
                  ),
                ),
              ),
              Text(
                formatTenge(s.cost),
                style: ZeusTextStyles.heading1.copyWith(
                  fontSize: 28,
                  height: 38 / 28,
                  color: const Color(0xFF0080FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: ZeusTextStyles.caption.copyWith(
            fontSize: 13,
            color: _grey,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Text(
        value,
        style: ZeusTextStyles.body.copyWith(
          fontWeight: FontWeight.w500,
          color: _ink,
        ),
      ),
    ],
  );
}
