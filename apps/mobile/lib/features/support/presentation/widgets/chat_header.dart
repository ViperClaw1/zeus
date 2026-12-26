import 'package:flutter/material.dart';
import 'package:zeus_mobile/app/widgets/card_back_button.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Шапка чата» (217:7020): back, the support tile, «Поддержка 24/7» and
/// «На связи • ответим за пару минут».
class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => goBack(context),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            visualDensity: VisualDensity.compact,
            icon: const ZeusIcon(ZeusIcons.chevronLeft, size: 24),
          ),
          const SizedBox(width: 4),
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ZeusColors.textPrimary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ZeusIcon(
              ZeusIcons.chat,
              size: 25,
              color: ZeusColors.surfaceCard,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.supportTitle,
                  style: ZeusTextStyles.heading3.copyWith(height: 23 / 17),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: ZeusColors.brandTeal,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(dimension: 6),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.supportOnline,
                        style: ZeusTextStyles.micro.copyWith(
                          color: ZeusColors.textSecondary,
                          height: 16 / 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
