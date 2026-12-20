import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/payout_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_card.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Финансы» (496:23472). The share exists only for closed months (after the
/// expenses are in), so instead of «Неделя · Месяц · Год» there is the list of
/// months; the current one is revenue only.
class PartnerFinanceScreen extends ConsumerWidget {
  const PartnerFinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final month = partnerDashboardProvider(StatsPeriod.month);
    final payouts = ref.watch(partnerPayoutsProvider);
    final paid = payouts.valueOrNull?.items ?? const <Payout>[];
    return PartnerPage(
      title: l10n.partnerTabFinance,
      onRefresh: () {
        ref
          ..invalidate(month)
          ..invalidate(partnerAccrualsProvider)
          ..invalidate(partnerPayoutsProvider);
        return Future.wait([
          ref.read(partnerAccrualsProvider.future),
          ref.read(partnerPayoutsProvider.future),
        ]);
      },
      children: [
        Loaded(
          value: payouts,
          onRetry: () => ref.invalidate(partnerPayoutsProvider),
          builder: (p) => _Debt(payouts: p),
        ),
        SectionTitle(
          l10n.partnerCurrentMonth(
            l10n.monthName(almatyTime(DateTime.now())),
          ),
        ),
        Loaded(
          value: ref.watch(month),
          onRetry: () => ref.invalidate(month),
          builder: (d) => DarkTiles(
            selected: 0,
            tiles: [
              (value: formatTenge(d.revenue), label: l10n.partnerRevenue),
              (value: l10n.count(d.sessions), label: l10n.partnerSessionsLabel),
              (value: l10n.kwhNumber(d.energyWh), label: l10n.partnerKwh),
            ],
          ),
        ),
        SectionTitle(l10n.partnerAccruals),
        Loaded(
          value: ref.watch(partnerAccrualsProvider),
          onRetry: () => ref.invalidate(partnerAccrualsProvider),
          builder: (months) => _Months(months: months),
        ),
        SectionTitle(l10n.partnerDocuments),
        PartnerItem(
          icon: ZeusIcons.documentDownload,
          title: l10n.partnerReport,
          subtitle: l10n.partnerReportHint,
          onTap: () => unawaited(context.push('/partner/finance/report')),
        ),
        SectionTitle(
          l10n.partnerPayouts,
          action: paid.length > 3 ? l10n.partnerAll : null,
          onAction: () => unawaited(context.push('/partner/finance/payouts')),
        ),
        if (payouts.hasValue && paid.isEmpty)
          Text(l10n.partnerNoPayouts, style: ZeusTextStyles.body),
        for (final p in paid.take(3)) PayoutItem(payout: p),
      ],
    );
  }
}

/// What ZEUS owes and has paid (496:23483).
class _Debt extends StatelessWidget {
  const _Debt({required this.payouts});

  final Payouts payouts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final paid = payouts.paid;
    final total = paid + payouts.owed;
    return PartnerCard(
      dark: true,
      children: [
        DarkCaption(l10n.partnerOwed),
        DarkAmount(formatTenge(payouts.owed)),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: total <= 0 ? 0 : paid / total,
            minHeight: 6,
            color: ZeusColors.brandCyan,
            backgroundColor: const Color(0x1FFFFFFF),
          ),
        ),
        Wrap(
          spacing: 12,
          alignment: WrapAlignment.spaceBetween,
          children: [
            DarkCaption(
              l10n.partnerPaidTotal(formatTenge(paid)),
              color: const Color(0xCCFFFFFF),
            ),
            DarkCaption(
              l10n.partnerAccruedTotal(formatTenge(total)),
              color: ZeusColors.brandCyan,
            ),
          ],
        ),
      ],
    );
  }
}

class _Months extends StatelessWidget {
  const _Months({required this.months});

  final List<AccrualMonth> months;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (months.isEmpty) {
      return Text(l10n.partnerShareLater, style: ZeusTextStyles.body);
    }
    return Column(
      spacing: 6,
      children: [
        for (final m in months)
          PartnerItem(
            icon: ZeusIcons.calendar,
            title: '${l10n.monthTitle(m.month)} · ${formatTenge(m.share)}',
            subtitle: l10n.partnerMonthHint(
              formatTenge(m.revenue),
              formatTenge(m.opex),
            ),
            onTap: () => unawaited(
              context.push(
                '/partner/finance/months/'
                '${m.month.toIso8601String().substring(0, 7)}',
              ),
            ),
          ),
      ],
    );
  }
}
