import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/stations_by_id.dart';
import 'package:zeus_admin/features/cameras/domain/camera.dart';
import 'package:zeus_admin/features/cameras/presentation/cameras_controller.dart';
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_tile.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Narrower tiles than this drop a column.
const _minTile = 280.0;

/// «06 СБ камеры» (346:3187): live tiles by station, 2×2 / 3×2 / 4×4 per
/// screen, more scroll. Not built (cameras.md): KPI tiles, events, archive,
/// «Скачать запись» — they need the recorders.
class CamerasScreen extends ConsumerWidget {
  const CamerasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return switch (ref.watch(camerasProvider)) {
      AsyncValue(valueOrNull: final all?) when all.isEmpty => AdminCard(
        child: ZeusEmptyState(
          icon: ZeusIcons.camera,
          title: l.camerasEmptyTitle,
          message: l.camerasEmptyText,
        ),
      ),
      AsyncValue(valueOrNull: final all?) => _Body(cameras: all),
      AsyncError(:final error) => AdminCard(
        child: ErrorView(
          message: AppFailure.from(error).message(l),
          retryLabel: l.retry,
          onRetry: () => ref.invalidate(camerasProvider),
        ),
      ),
      _ => const AdminCard(child: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.cameras});

  final List<AdminCamera> cameras;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationsByIdProvider);
    final layout = ref.watch(cameraLayoutProvider);
    final picked = ref.watch(cameraStationProvider);
    final counts = <String, int>{};
    for (final c in cameras) {
      counts.update(c.stationId, (n) => n + 1, ifAbsent: () => 1);
    }
    // A station the filter remembers may have lost its cameras.
    final station = counts.containsKey(picked) ? picked : null;
    final shown = [
      for (final c in cameras)
        if (station == null || c.stationId == station) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        _Toolbar(total: cameras.length, counts: counts, station: station),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const gap = 16.0;
              final columns = math.max(
                1,
                math.min(layout.columns, (box.maxWidth / _minTile).floor()),
              );
              final height = math.max<double>(
                160,
                (box.maxHeight - gap * (layout.rows - 1)) / layout.rows,
              );
              return GridView.builder(
                itemCount: shown.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: gap,
                  crossAxisSpacing: gap,
                  mainAxisExtent: height,
                ),
                itemBuilder: (_, i) => CameraTile(
                  camera: shown[i],
                  station: stations[shown[i].stationId],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Station chips with counts, the grid switch and «Перезагрузить камеры».
class _Toolbar extends ConsumerWidget {
  const _Toolbar({
    required this.total,
    required this.counts,
    required this.station,
  });

  final int total;
  final Map<String, int> counts;
  final String? station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final stations = ref.watch(stationsByIdProvider);
    final layout = ref.watch(cameraLayoutProvider);
    void pick(String? id) =>
        ref.read(cameraStationProvider.notifier).state = id;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ZeusTabChip(
          label: l.allStations,
          count: total,
          selected: station == null,
          onTap: () => pick(null),
        ),
        for (final MapEntry(key: id, value: n) in counts.entries)
          ZeusTabChip(
            label: stations[id]?.number ?? '…',
            count: n,
            selected: station == id,
            onTap: () => pick(id),
          ),
        _LayoutSwitch(
          layout: layout,
          onChanged: (v) => ref.read(cameraLayoutProvider.notifier).state = v,
        ),
        ZeusAdminButton(
          label: l.restartCameras,
          icon: ZeusIcons.refresh,
          onPressed: () => ref.read(cameraRestartProvider.notifier).state++,
        ),
      ],
    );
  }
}

/// «Сетка»: 2×2, 3×2, 4×4 in a white segmented box.
class _LayoutSwitch extends StatelessWidget {
  const _LayoutSwitch({required this.layout, required this.onChanged});

  final CameraLayout layout;
  final ValueChanged<CameraLayout> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final v in CameraLayout.values)
          Material(
            color: v == layout ? ZeusColors.textPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => onChanged(v),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  v.label,
                  style: ZeusTextStyles.label.copyWith(
                    color: v == layout
                        ? Colors.white
                        : ZeusColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
