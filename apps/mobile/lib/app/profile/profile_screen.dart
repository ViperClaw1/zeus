import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/app/profile/profile_cards.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Профиль» (Figma `217:6646`). «CO₂ сэкономлено» is a static placeholder
/// (docs/design.md, question 17); «Начать чат» opens a stub until the chat
/// (phase 5, question 18). Not shown: car data (question 16), the saved
/// Kaspi card (with the acquirer, Н7).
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
        const EcoCard(),
        SupportCard(onStartChat: () => context.push('/client/support')),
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
          icon: ZeusIcons.metricWallet,
          title: l10n.wallet,
          onTap: () => context.push('/client/profile/wallet'),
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
