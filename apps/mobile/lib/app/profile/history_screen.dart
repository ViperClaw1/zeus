import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/profile/history_controller.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «История зарядок» (Figma `219:8503`): `GET /sessions`, next page when
/// scrolled to the end. The station number comes from the stations list
/// (the session has only `stationId`).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(historyProvider);
    final numbers = <String, String>{
      for (final s in ref.watch(stationsProvider).valueOrNull ?? <Station>[])
        s.id: s.number,
    };
    final data = history.valueOrNull;
    return ProfilePage(
      title: l10n.chargingHistory,
      children: [
        if (data == null && history.hasError)
          ErrorView(
            message: AppFailure.from(history.error!).message(l10n),
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(historyProvider),
          )
        else if (data == null)
          const Center(child: CircularProgressIndicator())
        else if (data.items.isEmpty)
          Center(child: Text(l10n.historyEmpty, style: ZeusTextStyles.body))
        else ...[
          for (final s in data.items)
            HistoryRow(
              session: s,
              station: numbers[s.stationId] ?? l10n.station,
            ),
          if (data.loadingMore)
            const Center(child: CircularProgressIndicator())
          else if (data.hasMore)
            // Built lazily by the list: only when scrolled to the end.
            _OnShown(
              key: ValueKey(data.next),
              onShown: ref.read(historyProvider.notifier).loadMore,
            ),
        ],
      ],
    );
  }
}

/// Calls [onShown] once, the first time the list lays it out.
class _OnShown extends StatefulWidget {
  const _OnShown({required this.onShown, super.key});

  final VoidCallback onShown;

  @override
  State<_OnShown> createState() => _OnShownState();
}

class _OnShownState extends State<_OnShown> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onShown());
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 1);
}

/// One session (`219:8515`): bolt, station, date · kWh, cost, «Чек».
class HistoryRow extends StatelessWidget {
  const HistoryRow({required this.session, required this.station, super.key});

  final ChargingSession session;
  final String station;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat('d MMMM, HH:mm', locale).format(
      session.startedAt.toLocal(),
    );
    final kwh = l10n.energyKwh(
      (session.energyWh / 1000).toStringAsFixed(1).replaceAll('.', ','),
    );
    final receipt = session.receiptUrl;
    return ProfileCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ZeusColors.textPrimary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ZeusIcon(ZeusIcons.bolt, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station,
                  style: ZeusTextStyles.label.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '$date · $kwh',
                  style: ZeusTextStyles.micro.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatTenge(session.cost),
                style: ZeusTextStyles.label.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ZeusColors.actionLink,
                ),
              ),
              if (receipt != null) ...[
                const SizedBox(height: 8),
                _ReceiptChip(url: receipt, label: l10n.receipt),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// «Скачать чек»: opens the fiscal receipt outside the app.
class _ReceiptChip extends StatelessWidget {
  const _ReceiptChip({required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.backgroundApp,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 5, 11, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ZeusIcon(ZeusIcons.download, size: 13),
            const SizedBox(width: 8),
            Text(
              label,
              style: ZeusTextStyles.captionSmall.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
