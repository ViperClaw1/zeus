import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/file_picker.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Photos of the station card in the app; one change at a time.
class StationPhotos extends ConsumerStatefulWidget {
  const StationPhotos({required this.station, super.key});

  static const max = 10;

  final AdminStation station;

  @override
  ConsumerState<StationPhotos> createState() => _StationPhotosState();
}

class _StationPhotosState extends ConsumerState<StationPhotos> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() change) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await change();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final stations = ref.read(stationsProvider.notifier);
    final pick = ref.read(photoPickerProvider);
    final id = widget.station.id;
    await _run(() async {
      final file = await pick();
      if (file != null) await stations.addPhoto(id, file);
    });
  }

  Future<void> _delete(String url) async {
    final l = AppLocalizations.of(context);
    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.trash,
      title: l.deletePhotoTitle,
      message: l.deletePhotoText,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    final stations = ref.read(stationsProvider.notifier);
    await _run(() => stations.deletePhoto(widget.station.id, url));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final photos = widget.station.photos;
    return TitledCard(
      title: l.photosTitle,
      action: ZeusAdminButton(
        key: const Key('add-photo'),
        label: l.opexAdd,
        icon: ZeusIcons.add,
        type: ZeusAdminButtonType.secondary,
        compact: true,
        onPressed: _busy || photos.length >= StationPhotos.max ? null : _add,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (_busy) const LinearProgressIndicator(),
          if (photos.isEmpty)
            Text(
              l.photosEmpty,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final url in photos)
                  _Photo(
                    key: ValueKey(url),
                    url: url,
                    onDelete: _busy ? null : () => _delete(url),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.onDelete, super.key});

  final String url;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: 160,
      height: 120,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: ZeusColors.surfaceInput),
            Image.network(
              url,
              fit: BoxFit.cover,
              // Another origin without CORS (local MinIO) still shows.
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (_, _, _) => Center(
                child: Tooltip(
                  message: l.photoFailed,
                  child: const ZeusIcon(
                    ZeusIcons.gallery,
                    color: ZeusColors.textMuted,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: ZeusAdminIconButton(
                icon: ZeusIcons.trash,
                tooltip: l.delete,
                danger: true,
                onPressed: onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
