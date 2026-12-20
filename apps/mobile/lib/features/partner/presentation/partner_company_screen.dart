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
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Компания и реквизиты» (496:23620): view only, changes go through support.
/// The contract has its own screen, so there is no third card.
class PartnerCompanyScreen extends ConsumerWidget {
  const PartnerCompanyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PartnerPage(
      title: l10n.partnerCompany,
      back: true,
      onRefresh: () => ref.refresh(partnerProfileProvider.future),
      children: [
        Loaded(
          value: ref.watch(partnerProfileProvider),
          onRetry: () => ref.invalidate(partnerProfileProvider),
          builder: (p) => Column(
            spacing: 12,
            children: [_company(l10n, p), _payouts(l10n, p)],
          ),
        ),
        PartnerItem(
          icon: ZeusIcons.infoCircle,
          title: l10n.partnerRequisitesTitle,
          subtitle: l10n.partnerRequisitesHint,
        ),
        ZeusButton(
          label: l10n.partnerWriteSupport,
          type: ZeusButtonType.outline,
          onPressed: () => unawaited(context.push('/partner/support')),
        ),
      ],
    );
  }

  Widget _company(AppLocalizations l10n, PartnerProfile p) => PartnerCard(
    title: l10n.partnerCompanyCard,
    children: [
      InfoRow(l10n.partnerCompanyName, p.name ?? '—'),
      InfoRow(l10n.partnerTaxId, p.taxId ?? '—'),
      InfoRow(l10n.partnerContact, p.contactName ?? '—'),
      InfoRow(l10n.partnerLoginPhone, formatPhone(p.phone)),
      InfoRow('Email', p.email ?? '—'),
    ],
  );

  Widget _payouts(AppLocalizations l10n, PartnerProfile p) => PartnerCard(
    title: l10n.partnerPayouts,
    children: [
      InfoRow(l10n.partnerBank, p.bankName ?? '—'),
      InfoRow(l10n.partnerAccount, p.bankAccount ?? '—'),
      InfoRow(l10n.partnerSchedule, l10n.partnerMonthly),
      InfoRow(l10n.partnerShare, l10n.rates(p.ratesBp)),
    ],
  );
}
