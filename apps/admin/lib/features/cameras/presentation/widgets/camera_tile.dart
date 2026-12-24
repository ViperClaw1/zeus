import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_admin/features/cameras/data/cameras_repository.dart';
import 'package:zeus_admin/features/cameras/domain/camera.dart';
import 'package:zeus_admin/features/cameras/presentation/cameras_controller.dart';
import 'package:zeus_admin/features/cameras/presentation/widgets/camera_video.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// `ZEUS #24 · пр. Манаса, 101`; the station may be not loaded yet.
String stationLine(AdminStation? s) =>
    s == null ? '' : '${s.number} · ${s.address ?? s.name}';

/// The live video of [camera] with [overlay]; reconnects on «Перезагрузить
/// камеры».
class LiveVideo extends ConsumerWidget {
  const LiveVideo({required this.camera, required this.overlay, super.key});

  final AdminCamera camera;
  final VideoOverlay overlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restart = ref.watch(cameraRestartProvider);
    return CameraVideo(
      key: ValueKey('${camera.id} $restart'),
      url: whepUrl(ref.watch(appConfigProvider).apiBaseUrl, camera.id),
      token: () => ref.read(camerasRepositoryProvider).token(camera.id),
      overlay: overlay,
    );
  }
}

/// «Admin / Camera tile» (346:3157): the video under its name and place;
/// a tap opens the camera full screen.
class CameraTile extends StatelessWidget {
  const CameraTile({required this.camera, required this.station, super.key});

  final AdminCamera camera;
  final AdminStation? station;

  @override
  Widget build(BuildContext context) {
    void open() => context.go('${AdminSection.cameras.path}/${camera.id}');
    return Material(
      color: ZeusColors.textPrimary,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: LiveVideo(
          camera: camera,
          overlay: (state, retry) => Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  spacing: 8,
                  children: [
                    if (state == VideoState.playing) const LiveChip(),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _Plate(
                          on: state == VideoState.playing,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _line(camera.name, ZeusTextStyles.label),
                              _line(
                                stationLine(station),
                                ZeusTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: AppLocalizations.of(context).openFullScreen,
                      child: Material(
                        color: ZeusColors.videoTileControl,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: open,
                          borderRadius: BorderRadius.circular(10),
                          child: const Padding(
                            padding: EdgeInsets.all(7),
                            child: ZeusIcon(
                              ZeusIcons.maximize,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: VideoStatus(state: state, retry: retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _line(String text, TextStyle style) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: style.copyWith(
      color: style == ZeusTextStyles.label
          ? Colors.white
          : ZeusColors.textMuted,
    ),
  );
}

/// Text over the picture sits on a dark plate, as the time and REC of the
/// full-screen mockup (419:11898); without a picture the tile is the mockup.
class _Plate extends StatelessWidget {
  const _Plate({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => on
      ? DecoratedBox(
          decoration: BoxDecoration(
            color: ZeusColors.videoPlate,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: child,
          ),
        )
      : child;
}

/// The red «LIVE» pill while the video plays.
class LiveChip extends StatelessWidget {
  const LiveChip({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: ZeusColors.statusError,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        Text(
          'LIVE',
          style: ZeusTextStyles.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}

/// Centre of a player that does not play: connecting, no signal or a failed
/// connect with «Переподключить».
class VideoStatus extends StatelessWidget {
  const VideoStatus({required this.state, required this.retry, super.key});

  final VideoState state;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (icon, text) = switch (state) {
      VideoState.playing => (null, ''),
      VideoState.connecting => (ZeusIcons.camera, l.videoConnecting),
      VideoState.noSignal => (ZeusIcons.danger, l.videoNoSignal),
      VideoState.failed => (ZeusIcons.danger, l.videoFailed),
    };
    if (icon == null) return const SizedBox.shrink();
    final broken = state != VideoState.connecting;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        ZeusIcon(
          icon,
          size: 32,
          color: broken ? ZeusColors.statusError : ZeusColors.textSecondary,
        ),
        Text(
          text,
          style: ZeusTextStyles.caption.copyWith(
            color: ZeusColors.textSecondary,
          ),
        ),
        if (broken)
          TextButton(
            onPressed: retry,
            child: Text(
              l.videoReconnect,
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.brandCyan,
              ),
            ),
          ),
      ],
    );
  }
}
