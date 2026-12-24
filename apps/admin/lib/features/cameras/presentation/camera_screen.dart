import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/stations_by_id.dart';
import 'package:zeus_admin/features/cameras/domain/camera.dart';
import 'package:zeus_admin/features/cameras/presentation/cameras_controller.dart';
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_tile.dart';
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_video.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Narrower than this the station's other cameras are left out.
const _sideMinWidth = 1000.0;

/// «25 Камера · полный экран» (419:11835), outside the sidebar: the video
/// and the station's other cameras. Not built (cameras.md): snapshot,
/// fragment download, player controls and the 24 h timeline (archive),
/// detections and events.
class CameraScreen extends ConsumerWidget {
  const CameraScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(camerasProvider);
    final camera = async.valueOrNull?.where((c) => c.id == id).firstOrNull;
    return Scaffold(
      backgroundColor: ZeusColors.videoBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: switch ((camera, async)) {
            (final c?, AsyncValue(valueOrNull: final all?)) => _Body(
              camera: c,
              station: [
                for (final o in all)
                  if (o.stationId == c.stationId) o,
              ],
            ),
            (_, AsyncError(:final error)) => ErrorView(
              message: AppFailure.from(error).message(l),
              retryLabel: l.retry,
              onRetry: () => ref.invalidate(camerasProvider),
            ),
            (_, AsyncData()) => Column(
              children: [
                const _Back(),
                Expanded(child: ErrorView(message: l.cameraNotFound)),
              ],
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.camera, required this.station});

  final AdminCamera camera;

  /// All cameras of its station, [camera] among them.
  final List<AdminCamera> station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final place = stationLine(
      ref.watch(stationsByIdProvider)[camera.stationId],
    );
    final wide = MediaQuery.sizeOf(context).width >= _sideMinWidth;
    final white = ZeusTextStyles.label.copyWith(color: Colors.white);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Row(
          spacing: 14,
          children: [
            const _Back(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    camera.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZeusTextStyles.heading2.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZeusTextStyles.caption.copyWith(
                      color: ZeusColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ColoredBox(
                    color: ZeusColors.videoSurface,
                    child: LiveVideo(
                      camera: camera,
                      overlay: (state, retry) => Stack(
                        children: [
                          if (state == VideoState.playing)
                            const Positioned(
                              left: 20,
                              top: 20,
                              child: LiveChip(),
                            ),
                          Positioned.fill(
                            child: VideoStatus(state: state, retry: retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (wide)
                SizedBox(
                  width: 380,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      Text(l.stationCameras(station.length), style: white),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final c in station)
                            _Thumb(camera: c, current: c.id == camera.id),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// «Все камеры»: back to the grid, which keeps its filter and layout.
class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Material(
      color: ZeusColors.videoControl,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.go(AdminSection.cameras.path),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const ZeusIcon(ZeusIcons.arrowLeft, color: Colors.white),
              Text(
                AppLocalizations.of(context).allCameras,
                style: ZeusTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Another camera of the station: its name; a tap switches to it.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.camera, required this.current});

  final AdminCamera camera;
  final bool current;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 185,
    height: 104,
    child: Material(
      color: ZeusColors.videoSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: current
            ? const BorderSide(color: ZeusColors.brandCyan, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: current
            ? null
            : () => context.go('${AdminSection.cameras.path}/${camera.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Center(
                child: ZeusIcon(
                  ZeusIcons.camera,
                  size: 22,
                  color: ZeusColors.textSecondary,
                ),
              ),
              Text(
                camera.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ZeusTextStyles.caption.copyWith(
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
