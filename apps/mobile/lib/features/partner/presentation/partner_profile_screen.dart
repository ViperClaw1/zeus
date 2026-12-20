import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_profile.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_card.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Профиль» (496:23599) without LED screens and notifications. The menu
/// works also when the profile fails to load: the way out must stay.
class PartnerProfileScreen extends ConsumerWidget {
  const PartnerProfileScreen({required this.onLogout, super.key});

  /// The session belongs to the auth feature: the app wires it in.
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(partnerProfileProvider);
    final contract = profile.valueOrNull?.contractNumber;
    void open(String page) => unawaited(context.push('/partner/profile/$page'));
    return PartnerPage(
      title: l10n.profile,
      onRefresh: () => ref.refresh(partnerProfileProvider.future),
      children: [
        Loaded(
          value: profile,
          onRetry: () => ref.invalidate(partnerProfileProvider),
          builder: (p) => _Header(profile: p),
        ),
        Column(
          spacing: 6,
          children: [
            PartnerItem(
              icon: ZeusIcons.userTag,
              title: l10n.partnerCompany,
              subtitle: l10n.partnerCompanyHint,
              onTap: () => open('company'),
            ),
            PartnerItem(
              icon: ZeusIcons.shieldTick,
              title: l10n.partnerContract,
              subtitle: contract == null
                  ? l10n.partnerContractHint
                  : l10n.partnerContractNumber(contract),
              onTap: () => open('contract'),
            ),
            PartnerItem(
              icon: ZeusIcons.settingsBold,
              title: l10n.settings,
              subtitle: l10n.appLanguage,
              onTap: () => open('settings'),
            ),
            PartnerItem(
              icon: ZeusIcons.support,
              title: l10n.support247,
              subtitle: l10n.partnerSupportHint,
              onTap: () => unawaited(context.push('/partner/support')),
            ),
            PartnerItem(
              icon: ZeusIcons.logout,
              iconColor: ZeusColors.statusError,
              title: l10n.logout,
              titleColor: ZeusColors.statusError,
              trailing: const SizedBox.shrink(),
              onTap: () => unawaited(
                _logout(context, profile.valueOrNull?.phone),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// «Выйти из аккаунта?» (496:24166).
  Future<void> _logout(
    BuildContext context,
    String? phone,
  ) async {
    final l10n = AppLocalizations.of(context);
    final sure = await PartnerSheet.show<bool>(
      context,
      (sheet) => PartnerSheet(
        danger: true,
        icon: const ZeusIcon(
          ZeusIcons.logout,
          size: 28,
          color: ZeusColors.statusError,
        ),
        title: l10n.partnerLogoutTitle,
        text: phone == null
            ? l10n.partnerLogoutText
            : l10n.partnerLogoutPhone(formatPhone(phone)),
        actions: [
          ZeusButton(
            label: l10n.logout,
            onPressed: () => Navigator.of(sheet).pop(true),
          ),
          ZeusButton(
            label: l10n.cancel,
            type: ZeusButtonType.outline,
            onPressed: () => Navigator.of(sheet).pop(false),
          ),
        ],
      ),
    );
    if (sure ?? false) await onLogout();
  }
}

/// Black card with the initials (496:23603).
class _Header extends StatelessWidget {
  const _Header({required this.profile});

  final PartnerProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    return PartnerCard(
      dark: true,
      children: [
        Row(
          spacing: 14,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: ZeusColors.brandCyan,
              child: p.initials.isEmpty
                  ? const ZeusIcon(
                      ZeusIcons.user,
                      size: 24,
                      color: ZeusColors.surfaceCard,
                    )
                  : Text(
                      p.initials,
                      style: ZeusTextStyles.heading2.copyWith(
                        color: ZeusColors.surfaceCard,
                      ),
                    ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    p.name ?? l10n.partnerRole,
                    style: ZeusTextStyles.label.copyWith(
                      color: ZeusColors.surfaceCard,
                    ),
                  ),
                  DarkCaption(
                    [?p.contactName, formatPhone(p.phone)].join(' · '),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x3345E0FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      [
                        l10n.partnerStations(p.stationsTotal),
                        if (p.ratesBp.isNotEmpty)
                          l10n.partnerShareRate(l10n.rates(p.ratesBp)),
                      ].join(' · '),
                      style: ZeusTextStyles.captionSmall.copyWith(
                        fontWeight: FontWeight.w500,
                        color: ZeusColors.brandCyan,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
