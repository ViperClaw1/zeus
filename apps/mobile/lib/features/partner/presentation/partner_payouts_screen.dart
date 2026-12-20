import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/payout_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_card.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Выплаты» (496:23851): all of them by month.
class PartnerPayoutsScreen extends ConsumerWidget {
  const PartnerPayoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final payouts = ref.watch(partnerPayoutsProvider);
    return PartnerPage(
      title: l10n.partnerPayouts,
      back: true,
      onRefresh: () => ref.refresh(partnerPayoutsProvider.future),
      children: [
        if (payouts.valueOrNull case final p?) ...[
          PartnerCard(
            dark: true,
            children: [
              DarkCaption(l10n.partnerPaid),
              DarkAmount(formatTenge(p.paid)),
              DarkCaption(
                '${l10n.partnerOwed}: ${formatTenge(p.owed)}',
                color: ZeusColors.brandCyan,
              ),
            ],
          ),
          if (p.items.isEmpty)
            Text(l10n.partnerNoPayouts, style: ZeusTextStyles.body),
          ..._rows(l10n, p.items),
        ] else
          Loaded(
            value: payouts,
            onRetry: () => ref.invalidate(partnerPayoutsProvider),
            builder: (_) => const SizedBox.shrink(),
          ),
      ],
    );
  }

  List<Widget> _rows(AppLocalizations l10n, List<Payout> items) => [
    for (final (i, p) in items.indexed) ...[
      if (i == 0 || !DateUtils.isSameMonth(items[i - 1].paidOn, p.paidOn))
        SectionTitle(l10n.monthTitle(p.paidOn)),
      PayoutItem(payout: p),
    ],
  ];
}
