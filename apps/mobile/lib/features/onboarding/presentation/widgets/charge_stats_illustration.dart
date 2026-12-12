import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Slide 3: charge ring with metrics and the connected station (frame «83»).
/// Coordinates as in onboarding_illustrations.dart.
class ChargeStatsIllustration extends StatelessWidget {
  const ChargeStatsIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 22,
          top: 0,
          width: 346,
          height: 230.7,
          child: _Card(
            radius: 22.9,
            children: [
              Positioned(
                left: 25.6,
                top: 34.8,
                child: SvgPicture.asset(
                  'assets/onboarding/ring_track.svg',
                  width: 144.6,
                  height: 144.6,
                ),
              ),
              Positioned.fill(
                right: 346 - 183.1,
                child: SvgPicture.asset('assets/onboarding/ring_progress.svg'),
              ),
              Positioned(
                left: 25.6,
                top: 34.8,
                width: 144.6,
                height: 144.6,
                child: _RingLabel(caption: l10n.charging),
              ),
              const Positioned(
                left: 186.8,
                top: 20.1,
                width: 1,
                height: 193.2,
                child: ColoredBox(color: ZeusColors.backgroundApp),
              ),
              Positioned(
                left: 203.2,
                top: 27.5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 30.2,
                  children: [
                    _Metric(ZeusIcons.power, l10n.power, l10n.powerKw(150)),
                    _Metric(ZeusIcons.time, l10n.time, l10n.minutes(18)),
                    _Metric(ZeusIcons.cost, l10n.cost, l10n.onboardingDemoCost),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Positioned(
          left: 22,
          top: 240.7,
          width: 346,
          height: 109.9,
          child: _StationCard(),
        ),
      ],
    );
  }
}

/// The connected station under the ring.
class _StationCard extends StatelessWidget {
  const _StationCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Card(
      radius: 22,
      children: [
        Positioned(
          left: 17.4,
          top: 17.4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.6),
            child: Image.asset(
              'assets/onboarding/station.png',
              width: 76.9,
              height: 75.1,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          left: 109.9,
          top: 22.9,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.onboardingDemoName,
                style: ZeusTextStyles.bodyMedium,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.onboardingDemoPlace,
                style: ZeusTextStyles.caption.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l10n.onboardingDemoDistance,
                style: ZeusTextStyles.caption.copyWith(
                  color: ZeusColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 264.6,
          top: 25.6,
          child: Row(
            spacing: 5.5,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: ZeusColors.statusAvailable,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: 7.3),
              ),
              Text(
                l10n.stationFree,
                style: ZeusTextStyles.micro.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.radius, required this.children});

  final double radius;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Stack(clipBehavior: Clip.none, children: children),
  );
}

/// «64 %» and the caption in the middle of the ring.
class _RingLabel extends StatelessWidget {
  const _RingLabel({required this.caption});

  final String caption;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '64',
            style: ZeusTextStyles.display.copyWith(fontWeight: FontWeight.w400),
          ),
          Text(
            '%',
            style: ZeusTextStyles.heading2.copyWith(
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      Text(
        caption,
        style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary),
      ),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric(this.icon, this.label, this.value);

  final ZeusIcons icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 38.5,
        height: 38.5,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ZeusColors.surfaceInput,
          borderRadius: BorderRadius.circular(13.7),
        ),
        child: ZeusIcon(icon, size: 19.2),
      ),
      const SizedBox(width: 11),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Text(
            label,
            style: ZeusTextStyles.captionSmall.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
          Text(value, style: ZeusTextStyles.bodyMedium),
        ],
      ),
    ],
  );
}
