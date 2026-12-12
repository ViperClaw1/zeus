import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// Dark balance pill over the map: «124 434 ₸» and a white «+ Пополнить»
/// chip (Figma «Главная», 137:16610).
class ZeusBalancePill extends StatelessWidget {
  const ZeusBalancePill({
    required this.amount,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  final String amount;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 133),
    padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
    decoration: BoxDecoration(
      color: const Color(0xFF090A0A),
      borderRadius: BorderRadius.circular(21),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          amount,
          style: ZeusTextStyles.heading2.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: ZeusColors.surfaceCard,
            shadows: const [Shadow(color: Color(0x75FFFFFF), blurRadius: 14)],
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: ZeusColors.surfaceCard,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ZeusIcon(ZeusIcons.plus, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    actionLabel,
                    style: ZeusTextStyles.captionSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// White 28×44 map button in the zoom control's style («Моё местоположение»;
/// not in Figma, spec stations-map).
class ZeusMapButton extends StatelessWidget {
  const ZeusMapButton({
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1F000000),
          offset: Offset(0, 4),
          blurRadius: 14,
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 28,
          height: 44,
          child: Icon(
            icon,
            size: 18,
            color: ZeusColors.textPrimary,
            semanticLabel: semanticLabel,
          ),
        ),
      ),
    ),
  );
}

/// White «+ / −» map zoom control, 28 px wide (Figma «Зум», 650:1522).
class ZeusZoomControl extends StatelessWidget {
  const ZeusZoomControl({
    required this.onZoomIn,
    required this.onZoomOut,
    super.key,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1F000000),
          offset: Offset(0, 4),
          blurRadius: 14,
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _cell('+', onZoomIn),
          Container(width: 28, height: 1, color: const Color(0xFFE6E9E9)),
          _cell('−', onZoomOut),
        ],
      ),
    ),
  );

  Widget _cell(String sign, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: SizedBox(
      width: 28,
      height: 44,
      child: Center(
        child: Text(
          sign,
          style: ZeusTextStyles.heading2.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            height: 1,
            color: ZeusColors.textPrimary,
          ),
        ),
      ),
    ),
  );
}

/// Round dark 48 px icon button (Figma «Главная», profile).
class ZeusRoundButton extends StatelessWidget {
  const ZeusRoundButton({
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  final ZeusIcons icon;
  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Color(0x40000000),
          offset: Offset(0, 8),
          blurRadius: 12,
        ),
      ],
    ),
    child: Material(
      color: const Color(0xFF0A0B0B),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Semantics(
          label: semanticLabel,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: ZeusIcon(icon, size: 24, color: ZeusColors.surfaceCard),
            ),
          ),
        ),
      ),
    ),
  );
}
