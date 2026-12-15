import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/domain/station_qr.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_card_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// After a station QR: loads the station and goes on, replacing itself, to
/// the limit screen with the connector from [qrStartConnector], or to the
/// station card when a connector has to be picked (docs/design.md,
/// question 9). Back from either returns home.
class QrStartScreen extends ConsumerStatefulWidget {
  const QrStartScreen({required this.stationId, this.connector, super.key});

  final String stationId;

  /// `c` from the QR: the connector number on the station.
  final int? connector;

  @override
  ConsumerState<QrStartScreen> createState() => _QrStartScreenState();
}

class _QrStartScreenState extends ConsumerState<QrStartScreen> {
  var _gone = false;

  void _go(StationDetails d) {
    if (_gone) return;
    _gone = true;
    final start = qrStartConnector(d.station, widget.connector);
    final c = widget.connector;
    final to = start != null
        ? '/client/charge?station=${widget.stationId}&connector=${start.id}'
        : '/client/stations/${widget.stationId}${c == null ? '' : '?c=$c'}';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pushReplacement(to);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(stationDetailsProvider(widget.stationId));
    if (details case AsyncData(:final value)) _go(value);
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: SafeArea(
        child: switch (details) {
          AsyncError(:final error) => Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: CardBackButton(),
                ),
              ),
              Expanded(
                child: ErrorView(
                  message: error is AppFailure
                      ? error.message(l10n)
                      : l10n.errorUnknown,
                  retryLabel: error is NotFoundFailure ? null : l10n.retry,
                  onRetry: () =>
                      ref.invalidate(stationRequestProvider(widget.stationId)),
                ),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
