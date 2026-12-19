import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/finance/presentation/finance_controller.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/partner_payouts_drawer.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Выплаты партнёрам»: who is owed how much now, whatever the period above.
/// A row opens the partner's payouts.
class PartnersCard extends ConsumerWidget {
  const PartnersCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(payoutPartnersProvider);
    final partners = async.valueOrNull;
    final error = async.isLoading ? null : async.error;
    final grey = ZeusTextStyles.caption.copyWith(
      color: ZeusColors.textSecondary,
    );
    return AdminCard(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.partnersTitle, style: ZeusTextStyles.heading3),
            Text(l.partnersHint, style: grey),
            const SizedBox(height: 10),
            if (error != null)
              SizedBox(
                height: 160,
                child: ErrorView(
                  message: AppFailure.from(error).message(l),
                  retryLabel: l.retry,
                  onRetry: () => ref.invalidate(payoutPartnersProvider),
                ),
              )
            else if (partners == null)
              const Center(child: CircularProgressIndicator())
            else if (partners.isEmpty)
              Text(l.partnersEmpty, style: grey),
            for (final p in partners ?? const <PayoutPartner>[])
              _Row(partner: p),
          ],
        ),
      ),
    );
  }
}

// ponytail: each row asks for its own debt — a handful of partners; a list
// with debts in the API when they reach dozens.
class _Row extends ConsumerWidget {
  const _Row({required this.partner});

  final PayoutPartner partner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final payouts = ref.watch(partnerPayoutsProvider(partner.id)).valueOrNull;
    final last = payouts?.items.firstOrNull;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => PartnerPayoutsDrawer.show(context, partner),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
          ),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  l.partnerStations(partner.name, partner.stations),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ZeusTextStyles.bodyMedium,
                ),
              ),
              Expanded(
                child: Text(
                  last == null ? '' : l.lastPayout(l.dayDate(last.paidOn)),
                  style: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ),
              Text(
                payouts == null
                    ? '—'
                    : l.owedAmount(formatTenge(payouts.owed, withTiyn: true)),
                style: ZeusTextStyles.label,
              ),
              const ZeusIcon(
                ZeusIcons.arrowRight,
                size: 16,
                color: ZeusColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
