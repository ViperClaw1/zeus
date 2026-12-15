import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/widgets/limit_card.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';
import 'package:zeus_mobile/features/charging/presentation/start_session_controller.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_card_parts.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Limit and start (charging-session.md), in the style of Figma «Session
/// charge limit» (217:5443, 248:993): a limit in ₸ or kWh, the wallet
/// balance, «Начать зарядку». Combines stations, wallet and charging.
class ChargeLimitScreen extends ConsumerStatefulWidget {
  const ChargeLimitScreen({
    required this.stationId,
    required this.connectorId,
    super.key,
  });

  final String stationId;
  final String connectorId;

  @override
  ConsumerState<ChargeLimitScreen> createState() => _ChargeLimitScreenState();
}

class _ChargeLimitScreenState extends ConsumerState<ChargeLimitScreen> {
  ChargeLimit _limit = (unit: LimitUnit.money, value: moneyPresets.first);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(startSessionProvider, (_, next) => _onStart(next, l10n));
    final details = ref.watch(stationDetailsProvider(widget.stationId));
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: SafeArea(
        child: switch (details) {
          AsyncData(:final value) => _body(value, l10n),
          AsyncError(:final error) => ErrorView(
            message: error is AppFailure
                ? error.message(l10n)
                : l10n.errorUnknown,
            retryLabel: l10n.retry,
            onRetry: () =>
                ref.invalidate(stationRequestProvider(widget.stationId)),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _body(StationDetails d, AppLocalizations l10n) {
    final connector = d.station.connectors
        .where((c) => c.id == widget.connectorId)
        .firstOrNull;
    final balance = ref.watch(balanceProvider).valueOrNull;
    final error = limitError(_limit, d.pricePerKwh, balance);
    final needsMoney =
        error == LimitError.lowBalance || error == LimitError.overBalance;
    final starting = ref.watch(startSessionProvider).isLoading;
    return Column(
      children: [
        _Header(number: d.station.number, connector: connector),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [
              LimitCard(
                limit: _limit,
                pricePerKwh: d.pricePerKwh,
                onChanged: (l) => setState(() => _limit = l),
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText(error, l10n),
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.statusError,
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              if (balance != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    l10n.balanceLine(formatTenge(balance)),
                    style: ZeusTextStyles.caption.copyWith(
                      color: ZeusColors.textSecondary,
                    ),
                  ),
                ),
              ZeusButton(
                label: needsMoney ? l10n.topUpBalance : l10n.startCharging,
                loading: starting,
                onPressed: needsMoney
                    ? _topUp
                    : error != null || connector == null
                    ? null
                    : () => ref
                          .read(startSessionProvider.notifier)
                          .start(connector.id, _limit),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _errorText(LimitError e, AppLocalizations l10n) => switch (e) {
    LimitError.tooSmall =>
      _limit.unit == LimitUnit.money ? l10n.limitMinMoney : l10n.limitMinEnergy,
    LimitError.lowBalance => l10n.limitLowBalance,
    LimitError.overBalance => l10n.limitOverBalance,
  };

  Future<void> _topUp() async {
    await context.push('/client/topup');
    ref.invalidate(balanceProvider);
  }

  void _onStart(AsyncValue<String?> next, AppLocalizations l10n) {
    switch (next) {
      case AsyncData(value: final id?):
        context.pushReplacement('/client/session/$id');
      case AsyncError(error: InsufficientFundsFailure()):
        ref.invalidate(balanceProvider);
        _insufficientFunds(l10n);
      case AsyncError(:final error):
        final message = error is AppFailure
            ? error.message(l10n)
            : l10n.errorUnknown;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        // The connector or the station is gone: pick again on the card.
        // `go`, not `pop`: after a QR there is no card below (home → card).
        if (error is ConnectorBusyFailure ||
            error is ConnectorUnavailableFailure ||
            error is StationOfflineFailure) {
          context.go('/client/stations/${widget.stationId}');
        }
      default:
    }
  }

  void _insufficientFunds(AppLocalizations l10n) => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l10n.errorInsufficientFunds),
      content: Text(l10n.insufficientFundsHint),
      actions: [
        TextButton(
          onPressed: () => dialog.pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () {
            dialog.pop();
            _topUp();
          },
          child: Text(l10n.topUp),
        ),
      ],
    ),
  );
}

/// «Назад», the station number and the picked connector.
class _Header extends StatelessWidget {
  const _Header({required this.number, required this.connector});

  final String number;
  final StationConnector? connector;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = connector;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      child: Row(
        children: [
          const CardBackButton(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(number, style: ZeusTextStyles.heading2),
                if (c != null)
                  Text(
                    [
                      if (c.ocppConnectorId case final n?) l10n.port(n),
                      c.type.label,
                      l10n.powerKw(c.powerKw),
                    ].join(' · '),
                    style: ZeusTextStyles.caption.copyWith(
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
