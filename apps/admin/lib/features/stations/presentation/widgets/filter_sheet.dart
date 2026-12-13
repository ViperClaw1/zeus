import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «01.1 Фильтры» (657:17517): a draft, applied by «Показать N станций».
/// No city, firmware, idle fee, disabled stations or partner picker — the
/// contract has no such fields (plan, «Расхождения»).
class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key});

  static Future<void> show(BuildContext context) => ZeusAdminDrawer.show(
    context,
    width: 460,
    radius: 24,
    child: const FilterSheet(),
  );

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late final StationFilter _applied = ref.read(stationsFilterProvider);
  late StationOwner? _owner = _applied.owner;
  late Set<ConnectorType> _types = _applied.types;
  late Set<int> _powers = _applied.powers;
  late bool _barrier = _applied.barrier;

  StationFilter get _draft => StationFilter(
    owner: _owner,
    types: _types,
    powers: _powers,
    barrier: _barrier,
  );

  static Set<T> _toggle<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  void _clear() => setState(() {
    _owner = null;
    _types = const {};
    _powers = const {};
    _barrier = false;
  });

  void _apply() {
    ref.read(stationsFilterProvider.notifier).state = _draft;
    ref.read(stationsPageIndexProvider.notifier).state = 0;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(stationsProvider).valueOrNull ?? const [];
    final draft = _draft;
    final shown = StationsPage.of(
      all,
      search: ref.watch(stationsSearchProvider),
      tab: null,
      filter: draft,
      page: 0,
    ).found;
    ZeusFilterChip owner(StationOwner? value, String label) => ZeusFilterChip(
      label: label,
      selected: _owner == value,
      onTap: () => setState(() => _owner = value),
    );
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          _Header(count: draft.count, onClear: _clear),
          _Section(
            l.filterOwner,
            _chips([
              owner(null, l.tabAll),
              owner(StationOwner.zeus, 'ZEUS'),
              owner(StationOwner.partners, l.ownerPartners),
            ]),
          ),
          _Section(
            l.filterType,
            _chips([
              for (final t in ConnectorType.values)
                ZeusFilterChip(
                  label: t.label,
                  selected: _types.contains(t),
                  onTap: () => setState(() => _types = _toggle(_types, t)),
                ),
            ]),
          ),
          _Section(
            l.colPower,
            _chips([
              for (final kw in StationFilter.powersOf(all))
                ZeusFilterChip(
                  label: l.powerKw(kw),
                  selected: _powers.contains(kw),
                  onTap: () => setState(() => _powers = _toggle(_powers, kw)),
                ),
            ]),
          ),
          _Section(
            l.filterMore,
            _SwitchRow(
              title: l.filterBarrier,
              hint: l.filterBarrierHint,
              value: _barrier,
              onChanged: (v) => setState(() => _barrier = v),
            ),
          ),
          const Spacer(),
          _Footer(shown: shown, onClear: _clear, onApply: _apply),
        ],
      ),
    );
  }
}

/// «Фильтры · 4», «Сбросить всё», ✕.
class _Header extends StatelessWidget {
  const _Header({required this.count, required this.onClear});

  final int count;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      spacing: 16,
      children: [
        Expanded(
          child: Text(
            count == 0 ? l.filters : '${l.filters} · $count',
            style: ZeusTextStyles.heading2.copyWith(fontSize: 22),
          ),
        ),
        TextButton(
          onPressed: onClear,
          style: TextButton.styleFrom(
            foregroundColor: ZeusColors.actionLink,
            textStyle: ZeusTextStyles.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          child: Text(l.resetAll),
        ),
        IconButton(
          tooltip: l.close,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close, color: ZeusColors.textSecondary),
        ),
      ],
    );
  }
}

Widget _chips(List<Widget> chips) =>
    Wrap(spacing: 6, runSpacing: 6, children: chips);

/// Grey caption over its [child].
class _Section extends StatelessWidget {
  const _Section(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Text(
        title,
        style: ZeusTextStyles.caption.copyWith(
          fontWeight: FontWeight.w500,
          color: ZeusColors.textSecondary,
        ),
      ),
      child,
    ],
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      spacing: 10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ZeusTextStyles.bodyMedium.copyWith(fontSize: 14),
              ),
              Text(
                hint,
                style: ZeusTextStyles.caption.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        ZeusAdminSwitch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

/// «Сбросить» and «Показать N станций» under a rule.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.shown,
    required this.onClear,
    required this.onApply,
  });

  final int shown;
  final VoidCallback onClear;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      spacing: 20,
      children: [
        const Divider(height: 1, color: ZeusColors.borderDefault),
        Row(
          spacing: 10,
          children: [
            ZeusAdminButton(
              label: l.resetFilters,
              type: ZeusAdminButtonType.secondary,
              onPressed: onClear,
            ),
            Expanded(
              child: ZeusAdminButton(
                label: l.showStations(shown),
                onPressed: onApply,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
