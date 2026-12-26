import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/widgets/card_back_button.dart';
import 'package:zeus_mobile/app/widgets/failure_view.dart';
import 'package:zeus_mobile/app/widgets/receipt.dart';
import 'package:zeus_mobile/app/widgets/session_parts.dart';
import 'package:zeus_mobile/app/widgets/session_summary.dart';
import 'package:zeus_mobile/app/widgets/start_charge_button.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/charging/presentation/active_session.dart';
import 'package:zeus_mobile/features/charging/presentation/session_controller.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Charging screen skeleton (Figma «Зарядка идёт», 217:5380): heading with
/// the station, port and time; the gauge; telemetry; «Завершить сессию».
/// `completed` shows [SessionSummary]; `failed` keeps this layout with the
/// reason and «На главную».
class SessionScreen extends ConsumerWidget {
  const SessionScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider(id));
    // The wallet changes with the session: the settlement at the end.
    ref.listen(
      sessionProvider(id).select((s) => s.valueOrNull?.status),
      (_, _) {
        ref
          ..invalidate(balanceProvider)
          // The home card follows the session: shown, then gone at the end.
          ..invalidate(activeSessionProvider);
      },
    );
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: SafeArea(
        child: switch (session) {
          AsyncValue(:final value?) => _Body(session: value),
          AsyncError(:final error) => FailureView(
            error: error,
            onRetry: () => ref.invalidate(sessionProvider(id)),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.session});

  final ChargingSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = session;
    final balance = ref.watch(balanceProvider).valueOrNull;
    final station = ref.watch(
      stationsProvider.select(
        (l) => l.valueOrNull?.where((x) => x.id == s.stationId).firstOrNull,
      ),
    );
    final port = station?.connectors
        .where((c) => c.id == s.connectorId)
        .firstOrNull
        ?.ocppConnectorId;
    if (s.status == SessionStatus.completed) {
      return SessionSummary(
        session: s,
        station: station,
        // Settlement may land just after the final status: read it again.
        onHome: () => ref.invalidate(balanceProvider),
      );
    }
    const side = EdgeInsets.symmetric(horizontal: 20);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CardBackButton(),
              if (balance != null)
                ZeusBalancePill(
                  // The cost is taken off the balance as it grows; like the
                  // server, never below zero.
                  amount: formatTenge(
                    s.active ? max(0, balance - s.cost) : balance,
                  ),
                  actionLabel: l10n.topUp,
                  onAction: () => context.push('/client/topup'),
                ),
            ],
          ),
        ),
        Padding(
          padding: side,
          child: SessionHeading(
            session: s,
            where: [
              ?station?.number,
              if (port != null) l10n.port(port),
            ].join(' • '),
          ),
        ),
        Expanded(
          child: SessionVisual(session: s, money: balance),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              if (s.lowBalance) const LowBalanceBanner(),
              SessionTelemetry(session: s),
            ],
          ),
        ),
      ],
    );
    return Column(
      children: [
        // Fills the screen; scrolls when a short one has no room for it all.
        Expanded(
          child: CustomScrollView(
            primary: false,
            slivers: [
              SliverFillRemaining(hasScrollBody: false, child: content),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: _Action(session: s),
        ),
      ],
    );
  }
}

/// «Отменить» before the start, «Завершить сессию» while charging, a spinner
/// while stopping, «На главную» once it has ended — with «Начать зарядку»
/// above it when the station was lost.
class _Action extends ConsumerWidget {
  const _Action({required this.session});

  final ChargingSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (!session.active) {
      return Column(
        children: [
          // Interrupted, yet paid for what was charged.
          ReceiptButton(session: session),
          // The same connector: the cable may still be in the car.
          if (session.interrupted) ...[
            StartChargeButton(connectorId: session.connectorId),
            const SizedBox(height: 12),
          ],
          ZeusButton(
            label: l10n.toHome,
            onPressed: () {
              // Settlement may land just after the final status: read it again.
              ref.invalidate(balanceProvider);
              context.go('/client');
            },
          ),
        ],
      );
    }
    return ZeusButton(
      label: session.starting ? l10n.cancelCharging : l10n.stopCharging,
      loading: session.status == SessionStatus.stopping,
      onPressed: () async {
        final failure = await ref
            .read(sessionProvider(session.id).notifier)
            .stop();
        if (failure == null || !context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
      },
    );
  }
}
