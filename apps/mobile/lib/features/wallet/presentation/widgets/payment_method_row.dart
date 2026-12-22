import 'package:flutter/material.dart';
import 'package:zeus_mobile/features/wallet/domain/topup.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// A saved card (Figma 146:17528): monogram, bank or brand, «•••• 4408», ›.
/// A tap pays with it. The bank logo from the mockup is not in the API: every
/// card gets a monogram, like Halyk and Forte there.
class PaymentMethodRow extends StatelessWidget {
  const PaymentMethodRow({
    required this.card,
    required this.onTap,
    this.busy = false,
    super.key,
  });

  final SavedCard card;

  /// null — disabled (no valid amount, another payment running).
  final VoidCallback? onTap;
  final bool busy;

  static const _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    final brand = brandName(card.brand, AppLocalizations.of(context));
    final title = card.bankName ?? brand;
    return Opacity(
      opacity: onTap == null && !busy ? 0.5 : 1,
      child: Material(
        color: ZeusColors.surfaceInput,
        borderRadius: _radius,
        child: InkWell(
          borderRadius: _radius,
          onTap: busy ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                _Monogram(letter: title.characters.first),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: ZeusTextStyles.bodyMedium),
                      const SizedBox(height: 2),
                      Text(
                        brand,
                        style: ZeusTextStyles.captionSmall.copyWith(
                          color: ZeusColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  '•••• ${card.last4}',
                  style: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                if (busy)
                  const SizedBox.square(
                    dimension: 17,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const ZeusIcon(ZeusIcons.chevronRight, size: 17),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «Добавить способ оплаты +» (Figma 184:210): pays with a new card and
/// saves it.
class AddMethodRow extends StatelessWidget {
  const AddMethodRow({required this.onTap, this.busy = false, super.key});

  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null && !busy ? 0.5 : 1,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: busy ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context).topupAddMethod,
              style: ZeusTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            if (busy)
              const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const ZeusIcon(
                ZeusIcons.plus,
                size: 24,
                color: ZeusColors.brandCyan,
              ),
          ],
        ),
      ),
    ),
  );
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: ZeusColors.textPrimary,
      shape: BoxShape.circle,
    ),
    child: Text(
      letter.toUpperCase(),
      style: ZeusTextStyles.heading3.copyWith(
        color: ZeusColors.surfaceCard,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

String brandName(CardBrand brand, AppLocalizations l10n) => switch (brand) {
  CardBrand.visa => 'Visa',
  CardBrand.mastercard => 'Mastercard',
  CardBrand.unionpay => 'UnionPay',
  CardBrand.other => l10n.cardOther,
};
