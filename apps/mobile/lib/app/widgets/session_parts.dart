import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/widgets/energy_pulse.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «00:18:42».
String formatClock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final t = d.isNegative ? Duration.zero : d;
  return '${two(t.inHours)}:${two(t.inMinutes % 60)}:${two(t.inSeconds % 60)}';
}

/// «Зарядка идёт» and «ZEUS #04 • Порт #1 • 00:18:42»; the clock ticks
/// every second while the session is active.
class SessionHeading extends StatefulWidget {
  const SessionHeading({required this.session, required this.where, super.key});

  final ChargingSession session;

  /// «ZEUS #04 • Порт #1», empty until the station list has loaded.
  final String where;

  @override
  State<SessionHeading> createState() => _SessionHeadingState();
}

class _SessionHeadingState extends State<SessionHeading> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.session.active) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = widget.session;
    final line = [
      if (widget.where.isNotEmpty) widget.where,
      if (!s.starting) formatClock(s.elapsed(DateTime.now())),
    ].join(' • ');
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sessionTitle(s, l10n),
            style: ZeusTextStyles.heading2.copyWith(
              fontSize: 21,
              color: const Color(0xFF24282C),
            ),
          ),
          if (line.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              line,
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.actionLink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Heading for each state; a failure says why (`failureReason`).
String sessionTitle(ChargingSession s, AppLocalizations l10n) =>
    switch (s.status) {
      SessionStatus.pending || SessionStatus.authorized => l10n.sessionStarting,
      SessionStatus.charging => l10n.sessionCharging,
      SessionStatus.stopping => l10n.sessionStopping,
      SessionStatus.completed => l10n.sessionCompleted,
      SessionStatus.failed => switch (s.failureReason) {
        'cancelled' => l10n.sessionCancelled,
        'station_offline' => l10n.sessionStationOffline,
        'station_reset' => l10n.sessionStationReset,
        _ => l10n.sessionNotStarted,
      },
    };

/// The gauge over the car (217:5405): SoC «Батарея» when the station sends
/// it, else the share of the money spent; «—» until the first reading.
class SessionVisual extends StatelessWidget {
  const SessionVisual({required this.session, this.money, super.key});

  final ChargingSession session;

  /// The balance at the start, tiyn; `null` until it has loaded.
  final int? money;

  static const List<Color> _fade = [
    ZeusColors.backgroundApp,
    Color(0x00EEEEEE),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = session;
    // Edge to edge (the screen pads only the other parts); the car sits at
    // the bottom and slides under the gauge on short screens.
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Stack(
            children: [
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      ..._fade,
                      Color(0x00EEEEEE),
                      ZeusColors.backgroundApp,
                    ],
                    stops: [0, 0.25, 0.75, 1],
                  ),
                ),
                child: Image.asset(
                  'assets/charging/car.jpg',
                  fit: BoxFit.fitWidth,
                ),
              ),
              if (s.status == SessionStatus.charging)
                const Positioned.fill(child: EnergyPulse()),
            ],
          ),
        ),
        // Soft top edge where a short screen cuts the photo.
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 40,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _fade,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 9),
            // Counts up on open and glides between updates (562:1208).
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: s.progress(money).clamp(0, 1)),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, p, _) => ZeusChargeGauge(
                progress: p,
                value: s.waitingForReading ? '—' : '${(p * 100).floor()}%',
                label: s.waitingForReading
                    ? l10n.gaugeWaiting
                    : s.socPercent != null
                    ? l10n.gaugeBattery
                    : l10n.gaugeSpent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 2×2 tiles (217:5415). «Время» replaces «+420 км/ч»: no range data
/// (design.md, open questions).
class SessionTelemetry extends StatelessWidget {
  const SessionTelemetry({required this.session, super.key});

  final ChargingSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = session;
    Widget row(Widget a, Widget b) => Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: 6),
        Expanded(child: b),
      ],
    );
    return Column(
      children: [
        row(
          ZeusMetricTile(
            value: l10n.powerKw((s.powerW / 1000).round()),
            label: l10n.power,
            icon: ZeusIcons.metricBolt,
          ),
          ZeusMetricTile(
            value: l10n.energyKwh((s.energyWh / 1000).toStringAsFixed(1)),
            label: l10n.energyReceived,
            icon: ZeusIcons.metricCar,
          ),
        ),
        const SizedBox(height: 6),
        row(
          ZeusMetricTile(
            value: l10n.minutesValue(s.elapsed(DateTime.now()).inMinutes),
            label: l10n.chargingTime,
            icon: ZeusIcons.time,
          ),
          ZeusMetricTile(
            value: formatTenge(s.cost),
            label: l10n.cost,
            icon: ZeusIcons.metricWallet,
          ),
        ),
      ],
    );
  }
}

/// «Зарядка остановлена: на балансе осталось около 100 ₸…» and «Пополнить»:
/// the system stopped the session ([ChargingSession.lowBalance]).
class LowBalanceBanner extends StatelessWidget {
  const LowBalanceBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: ZeusColors.textPrimary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const ZeusIcon(ZeusIcons.danger, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.lowBalanceStopped,
              style: ZeusTextStyles.caption.copyWith(color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: () => context.push('/client/topup'),
            child: Text(
              l10n.topUp,
              style: ZeusTextStyles.label.copyWith(
                color: ZeusColors.brandCyan,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
