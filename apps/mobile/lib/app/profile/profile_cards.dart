import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/features/profile/data/profile_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Header (`217:6658`): avatar, phone from `GET /me` (no name in the API),
/// «Пользователь». No «›»: there is no profile editing yet.
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phone = ref.watch(phoneProvider).valueOrNull;
    return ProfileCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 37.4,
            height: 37.4,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: ZeusColors.textPrimary,
              shape: BoxShape.circle,
            ),
            child: const ZeusIcon(
              ZeusIcons.user,
              size: 19,
              color: ZeusColors.surfaceCard,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    phone == null ? '' : formatPhone(phone),
                    key: const Key('profilePhone'),
                    style: ZeusTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 23 / 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.roleClient,
                    style: ZeusTextStyles.caption.copyWith(
                      color: const Color(0xFF92959D),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «Мой автомобиль» (`217:7084`). ponytail: the picture from the mock-up
/// as a placeholder — no car in the API yet (docs/design.md, question 16).
class CarPlaceholderCard extends StatelessWidget {
  const CarPlaceholderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProfileCard(
      radius: 20,
      child: SizedBox(
        height: 147,
        child: Stack(
          children: [
            Positioned(
              left: 16,
              top: 15,
              child: Text(
                l10n.myCar.toUpperCase(),
                style: ZeusTextStyles.micro.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            Positioned(
              left: 16,
              top: 34,
              width: 120,
              child: Text(
                l10n.myCarSoon,
                style: ZeusTextStyles.caption.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            // Crop of the Figma fill: 117.95% × 154.9%, offset −8.14% / −28.43%.
            Positioned(
              left: 118,
              top: 45,
              width: 240,
              height: 102,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: OverflowBox(
                  maxWidth: 240 * 1.1795,
                  maxHeight: 102 * 1.549,
                  alignment: const Alignment(-0.095, 0.036),
                  child: Image.asset(
                    'assets/profile/car_placeholder.png',
                    width: 240 * 1.1795,
                    height: 102 * 1.549,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «Баланс и способ оплаты» (`217:6677`) without the saved card: cards come
/// with the acquirer (Н7).
class BalanceCard extends StatelessWidget {
  const BalanceCard({required this.balance, required this.onTopUp, super.key});

  /// Tiyn; `null` while loading or on error (the amount is hidden).
  final int? balance;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = balance;
    return Material(
      color: ZeusColors.textPrimary,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.balanceZeus,
                    style: ZeusTextStyles.caption.copyWith(
                      color: const Color(0xFFB5C5DC),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    amount == null ? '—' : formatTenge(amount),
                    style: ZeusTextStyles.balance.copyWith(
                      fontSize: 30,
                      color: ZeusColors.surfaceCard,
                    ),
                  ),
                ],
              ),
            ),
            Material(
              color: ZeusColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onTopUp,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      const ZeusIcon(ZeusIcons.plus, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        l10n.topUp,
                        style: ZeusTextStyles.label.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
