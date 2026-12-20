import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/filter_sheet.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_create_dialog.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/stations_table.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «01 Станции» (655:17062) without aggregates (Н9): KPI tiles, status
/// tabs, the filter panel (01.1), the table, 8 rows a page. Search lives in
/// the topbar.
class StationsScreen extends ConsumerWidget {
  const StationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(stationsProvider);
    final page = ref.watch(stationsPageProvider);
    return switch (all) {
      AsyncData(value: final stations) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Kpi(stations: stations),
          const SizedBox(height: 24),
          Expanded(
            child: AdminCard(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: _Table(page: page.requireValue),
              ),
            ),
          ),
        ],
      ),
      AsyncError(:final error) => AdminCard(
        child: ErrorView(
          message: AppFailure.from(error).message(l),
          retryLabel: l.retry,
          onRetry: () => ref.invalidate(stationsProvider),
        ),
      ),
      _ => const AdminCard(child: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.stations});

  final List<AdminStation> stations;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    int count(Set<StationState> states) =>
        stations.where((s) => states.contains(s.state)).length;
    final tiles = [
      ZeusKpiTile(
        value: '${stations.length}',
        label: l.kpiTotal,
        icon: ZeusIcons.flash,
      ),
      ZeusKpiTile(
        value: '${count({StationState.online, StationState.charging})}',
        label: l.kpiActive,
        icon: ZeusIcons.batteryCharging,
        trend: l.kpiCharging(count({StationState.charging})),
      ),
      ZeusKpiTile(
        value: '${count({StationState.error, StationState.offline})}',
        label: l.kpiFaulty,
        icon: ZeusIcons.danger,
        trend: l.kpiAttention,
      ),
    ];
    // Equal heights: «Станций всего» has no trend line (no data before Н9).
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, tile) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 20),
            Expanded(child: tile),
          ],
        ],
      ),
    );
  }
}

class _Table extends ConsumerWidget {
  const _Table({required this.page});

  final StationsPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filters = ref.watch(stationsFilterProvider).count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text(l.allStations, style: ZeusTextStyles.heading3),
              ),
              ZeusAdminIconButton(
                icon: ZeusIcons.filter,
                tooltip: l.filters,
                selected: filters > 0,
                onPressed: () => FilterSheet.show(context),
              ),
              ZeusAdminButton(
                label: l.addStation,
                icon: ZeusIcons.add,
                compact: true,
                onPressed: () async {
                  final id = await StationCreateDialog.show(context);
                  if (id != null && context.mounted) {
                    context.go('${AdminSection.stations.path}/$id');
                  }
                },
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: _Tabs(page: page),
        ),
        const SizedBox(height: 12),
        const StationsHeadRow(),
        Expanded(
          child: page.rows.isEmpty
              ? ZeusEmptyState(
                  icon: ZeusIcons.search,
                  title: l.nothingFound,
                  message: l.nothingFoundText,
                )
              : ListView(
                  children: [
                    for (final s in page.rows) StationRow(station: s),
                  ],
                ),
        ),
        ZeusPagination(
          caption: l.shownOf(page.rows.length, page.total),
          page: page.page,
          pageCount: page.pageCount,
          onPage: (i) => ref.read(stationsPageIndexProvider.notifier).state = i,
          previousTooltip: l.prevPage,
          nextTooltip: l.nextPage,
        ),
        Text(
          l.disabledHint,
          style: ZeusTextStyles.caption.copyWith(
            color: ZeusColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Status tabs with counters; scroll sideways when a narrow
/// window can't fit all six.
class _Tabs extends ConsumerWidget {
  const _Tabs({required this.page});

  final StationsPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tab = ref.watch(stationsTabProvider);
    ZeusTabChip chip(StationState? state, String label, int count) =>
        ZeusTabChip(
          label: label,
          count: count,
          selected: tab == state,
          onTap: () {
            ref.read(stationsTabProvider.notifier).state = state;
            ref.read(stationsPageIndexProvider.notifier).state = 0;
          },
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 12,
        children: [
          chip(null, l.tabAll, page.found),
          for (final (state, label) in [
            (StationState.online, l.stateOnline),
            (StationState.charging, l.tabCharging),
            (StationState.offline, l.stateOffline),
            (StationState.error, l.stateError),
            (StationState.disabled, l.tabDisabled),
          ])
            chip(state, label, page.counts[state]!),
        ],
      ),
    );
  }
}
