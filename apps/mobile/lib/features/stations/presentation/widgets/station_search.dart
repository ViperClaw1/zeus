import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/station_filter_controller.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Search over the map and the filter chips (spec stations-map). With text:
/// results instead of the chips; a tap returns the station to [onPick] and
/// clears the search.
class StationSearch extends ConsumerStatefulWidget {
  const StationSearch({required this.onPick, super.key});

  final ValueChanged<Station> onPick;

  @override
  ConsumerState<StationSearch> createState() => _StationSearchState();
}

class _StationSearchState extends ConsumerState<StationSearch> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  StateController<String> get _query => ref.read(stationQueryProvider.notifier);

  void _pick(Station s) {
    _text.clear();
    _query.state = '';
    FocusScope.of(context).unfocus();
    widget.onPick(s);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final searching = ref.watch(stationQueryProvider).trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZeusSearchField(
          controller: _text,
          hint: l10n.searchHint,
          onChanged: (q) => _query.state = q,
        ),
        const SizedBox(height: 8),
        if (searching)
          _Results(onPick: _pick, l10n: l10n)
        else
          _Chips(l10n: l10n),
      ],
    );
  }
}

class _Chips extends ConsumerWidget {
  const _Chips({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(stationFilterProvider);
    final notifier = ref.read(stationFilterProvider.notifier);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: 8,
        children: [
          for (final type in const [
            ConnectorType.ccs2,
            ConnectorType.type2,
            ConnectorType.gbt,
          ])
            ZeusChip(
              label: type.label,
              selected: filter.types.contains(type),
              onTap: () => notifier.state = filter.toggle(type),
            ),
          ZeusChip(
            label: l10n.filterFast,
            selected: filter.fast,
            onTap: () => notifier.state = filter.toggleFast(),
          ),
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.onPick, required this.l10n});

  final ValueChanged<Station> onPick;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);
    return Material(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 280),
        child: results.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.nothingFound,
                  style: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              )
            : ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final s in results)
                    ListTile(
                      title: Text(s.number, style: ZeusTextStyles.label),
                      subtitle: Text(
                        [s.name, ?s.address].join(' · '),
                        style: ZeusTextStyles.caption.copyWith(
                          color: ZeusColors.textSecondary,
                        ),
                      ),
                      onTap: () => onPick(s),
                    ),
                ],
              ),
      ),
    );
  }
}
