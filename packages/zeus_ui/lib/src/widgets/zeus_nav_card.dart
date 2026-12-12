import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// White card «icon · title / subtitle · ›» (Figma «Ближайшая зарядная
/// станция», «Построить маршрут»). `onTap == null` → not tappable.
class ZeusNavCard extends StatelessWidget {
  const ZeusNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    super.key,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(22));

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: _radius,
      boxShadow: [
        BoxShadow(
          color: Color(0x30000000),
          offset: Offset(0, 13),
          blurRadius: 22.5,
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: _radius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.5, 15.5, 14.5, 15.5),
          child: Row(
            children: [
              Container(
                width: 38.5,
                height: 38.5,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZeusColors.surfaceInput,
                  borderRadius: BorderRadius.circular(14.6),
                ),
                child: icon,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: ZeusTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w500,
                        color: ZeusColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: ZeusTextStyles.caption.copyWith(
                        color: ZeusColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const ZeusIcon(ZeusIcons.chevronRight, size: 17.4),
            ],
          ),
        ),
      ),
    ),
  );
}
