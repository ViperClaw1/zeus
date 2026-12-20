import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/station_card.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Мои станции» (496:23275): the tiles filter, the search is by number and
/// address. No filter icon: the tiles are all there is to filter by.
class PartnerStationsScreen extends ConsumerStatefulWidget {
  const PartnerStationsScreen({super.key});

  @override
  ConsumerState<PartnerStationsScreen> createState() =>
      _PartnerStationsScreenState();
}

class _PartnerStationsScreenState extends ConsumerState<PartnerStationsScreen> {
  static final List<bool Function(PartnerStation)> _filters = [
    (_) => true,
    (s) => s.online,
    (s) => !s.online,
  ];

  var _filter = 0;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stations = ref.watch(partnerStationsProvider);
    final all = stations.valueOrNull;
    final shown = [
      for (final s in all ?? const <PartnerStation>[])
        if (_filters[_filter](s) && s.matches(_query)) s,
    ];
    String count(int i) =>
        all == null ? '—' : '${all.where(_filters[i]).length}';
    return PartnerPage(
      title: l10n.partnerMyStations,
      onRefresh: () {
        ref.invalidate(partnerStatsProvider);
        return ref.refresh(partnerStationsProvider.future);
      },
      children: [
        DarkTiles(
          selected: _filter,
          onTap: (i) => setState(() => _filter = i),
          tiles: [
            (value: count(0), label: l10n.partnerAllStations),
            (value: count(1), label: l10n.partnerOnline),
            (value: count(2), label: l10n.partnerOffline),
          ],
        ),
        _Search(
          hint: l10n.partnerSearchHint,
          onChanged: (text) => setState(() => _query = text),
        ),
        if (all == null)
          Loaded(
            value: stations,
            onRetry: () => ref.invalidate(partnerStationsProvider),
            builder: (_) => const SizedBox.shrink(),
          )
        else if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              all.isEmpty ? l10n.partnerNoStations : l10n.partnerNothingFound,
              textAlign: TextAlign.center,
              style: ZeusTextStyles.body,
            ),
          )
        else
          for (final s in shown)
            PartnerStationTile(key: ValueKey(s.id), station: s),
      ],
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide.none,
    );
    return TextField(
      onChanged: onChanged,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      style: ZeusTextStyles.body,
      decoration: InputDecoration(
        filled: true,
        fillColor: ZeusColors.surfaceCard,
        hintText: hint,
        hintStyle: ZeusTextStyles.body.copyWith(color: ZeusColors.textMuted),
        prefixIcon: const Padding(
          padding: EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: ZeusIcon(
            ZeusIcons.search,
            size: 18,
            color: ZeusColors.textMuted,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}
