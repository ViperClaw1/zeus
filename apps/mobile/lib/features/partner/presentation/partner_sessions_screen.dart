import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Сессии · ZEUS #24» (496:23771) by day, the next page when scrolled to the
/// end. Without the tiles: the same numbers are on the station.
class PartnerSessionsScreen extends ConsumerWidget {
  const PartnerSessionsScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final station = ref.watch(partnerStationProvider(id)).valueOrNull?.station;
    final sessions = ref.watch(partnerSessionsProvider(id));
    final page = sessions.valueOrNull;
    return PartnerPage(
      title: [l10n.partnerSessionsLabel, ?station?.number].join(' · '),
      back: true,
      onRefresh: () => ref.refresh(partnerSessionsProvider(id).future),
      children: [
        if (page == null)
          Loaded(
            value: sessions,
            onRetry: () => ref.invalidate(partnerSessionsProvider(id)),
            builder: (_) => const SizedBox.shrink(),
          )
        else if (page.items.isEmpty)
          Text(l10n.partnerNoSessions, style: ZeusTextStyles.body)
        else ...[
          ..._rows(l10n, page.items, {
            for (final c in station?.connectors ?? const <PartnerConnector>[])
              c.id: c,
          }),
          if (page.loadingMore)
            const Center(child: CircularProgressIndicator())
          else if (page.hasMore)
            // Built lazily by the list: only when scrolled to the end.
            LoadMoreTrigger(
              key: ValueKey(page.next),
              onShown: ref.read(partnerSessionsProvider(id).notifier).loadMore,
            ),
        ],
      ],
    );
  }

  List<Widget> _rows(
    AppLocalizations l10n,
    List<PartnerSession> items,
    Map<String, PartnerConnector> connectors,
  ) {
    final now = almatyTime(DateTime.now());
    return [
      for (final (i, s) in items.indexed) ...[
        if (i == 0 || !DateUtils.isSameDay(items[i - 1].startedAt, s.startedAt))
          SectionTitle(l10n.dayTitle(s.startedAt, now)),
        PartnerItem(
          icon: ZeusIcons.flash,
          darkIcon: s.active,
          title: l10n.sessionTitle(s),
          subtitle: l10n.connectorTitle(connectors[s.connectorId]),
          trailing: _Amount(session: s),
        ),
      ],
    ];
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.session});

  final PartnerSession session;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    spacing: 2,
    children: [
      Text(formatTenge(session.cost), style: ZeusTextStyles.label),
      Text(
        AppLocalizations.of(context).kwh(session.energyWh),
        style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary),
      ),
    ],
  );
}
