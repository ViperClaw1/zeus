import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Кнопка / Назад» (466:2642): white 36×36, radius 12.
class CardBackButton extends StatelessWidget {
  const CardBackButton({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.surfaceCard,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.pop(),
      child: Semantics(
        button: true,
        label: AppLocalizations.of(context).back,
        child: const SizedBox.square(
          dimension: 36,
          child: Center(child: ZeusIcon(ZeusIcons.arrowLeft)),
        ),
      ),
    ),
  );
}

/// «Станция доступна» (217:4902): dot in the pin colour and the status.
class StationStatusPill extends StatelessWidget {
  const StationStatusPill({required this.marker, super.key});

  final StationMarker marker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (color, text) = switch (marker) {
      StationMarker.available => (
        ZeusColors.statusAvailable,
        l10n.stationAvailable,
      ),
      StationMarker.busy => (ZeusColors.pinBusy, l10n.stationBusy),
      StationMarker.offline => (ZeusColors.pinOffline, l10n.stationDown),
    };
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFCFCFC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const SizedBox.square(dimension: 12),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: ZeusTextStyles.body.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// «120 кВт · Мощность» and «19 ₸ · за 1 кВт·ч» side by side.
class StationStats extends StatelessWidget {
  const StationStats({
    required this.maxPowerKw,
    required this.pricePerKwh,
    super.key,
  });

  final int maxPowerKw;

  /// Tiyn.
  final int pricePerKwh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: StationStatTile(
            icon: const ZeusIcon(ZeusIcons.bolt),
            value: l10n.powerKw(maxPowerKw),
            caption: l10n.power,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StationStatTile(
            icon: const ZeusIcon(ZeusIcons.tariff, size: 26),
            value: formatTenge(pricePerKwh, withTiyn: true),
            caption: l10n.perKwh,
          ),
        ),
      ],
    );
  }
}

/// «120 кВт / Мощность» tile (217:4915): dark icon square, value, caption.
class StationStatTile extends StatelessWidget {
  const StationStatTile({
    required this.icon,
    required this.value,
    required this.caption,
    super.key,
  });

  final Widget icon;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(21),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D000000),
          offset: Offset(0, 13),
          blurRadius: 22.5,
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 38.5,
          height: 38.5,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ZeusColors.textPrimary,
            borderRadius: BorderRadius.circular(14.6),
          ),
          child: icon,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZeusTextStyles.heading3.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 4),
              Text(
                caption,
                style: ZeusTextStyles.caption.copyWith(
                  color: const Color(0xFF898C92),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Photos 188 px, radius 24; swipe with dots when there are several, a grey
/// box with a bolt when there are none.
class StationPhotos extends StatefulWidget {
  const StationPhotos({required this.urls, super.key});

  final List<String> urls;

  @override
  State<StationPhotos> createState() => _StationPhotosState();
}

class _StationPhotosState extends State<StationPhotos> {
  var _page = 0;

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 188,
        color: ZeusColors.borderDefault,
        child: urls.isEmpty
            ? const Center(child: ZeusIcon(ZeusIcons.bolt, size: 48))
            : Stack(
                children: [
                  PageView(
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final url in urls)
                        Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                    ],
                  ),
                  if (urls.length > 1)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 12,
                      child: Center(
                        child: ZeusPageDots(count: urls.length, index: _page),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
