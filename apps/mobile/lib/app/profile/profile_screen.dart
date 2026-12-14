import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/app/profile/profile_cards.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Профиль» (Figma `217:6646`). Not shown until answered by the customer
/// (docs/design.md, questions 16–18): car data, «CO₂ сэкономлено», the
/// saved Kaspi card, «Поддержка 24/7» (chat or WhatsApp).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ProfilePage(
      title: l10n.profile,
      children: [
        const ProfileHeader(),
        const CarPlaceholderCard(),
        BalanceCard(
          balance: ref.watch(balanceProvider).valueOrNull,
          onTopUp: () => context.push('/client/topup'),
        ),
        ProfileMenuItem(
          icon: ZeusIcons.settingsBold,
          title: l10n.settings,
          onTap: () => context.push('/client/profile/settings'),
        ),
        ProfileMenuItem(
          icon: ZeusIcons.clock,
          title: l10n.chargingHistory,
          onTap: () => context.push('/client/profile/history'),
        ),
        ProfileMenuItem(
          icon: ZeusIcons.infoCircle,
          title: l10n.aboutApp,
          onTap: () => context.push('/client/profile/about'),
        ),
      ],
    );
  }
}
