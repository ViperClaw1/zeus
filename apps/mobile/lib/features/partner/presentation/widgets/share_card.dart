import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Ваша доля за ноябрь» of the last closed month and the debt (496:23247).
class ShareCard extends StatelessWidget {
  const ShareCard({required this.dashboard, super.key});

  final PartnerDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final month = dashboard.closedMonth;
    return PartnerCard(
      dark: true,
      children: [
        DarkCaption(
          month == null
              ? l10n.partnerShareLater
              : l10n.partnerShareFor(l10n.monthName(month)),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: DarkAmount(
                month == null ? '—' : formatTenge(dashboard.partnerShare),
              ),
            ),
            _details(context, l10n),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Divider(height: 1, color: Color(0x1FFFFFFF)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.partnerOwed,
              style: ZeusTextStyles.label.copyWith(
                color: ZeusColors.surfaceCard,
              ),
            ),
            Text(
              formatTenge(dashboard.owed),
              style: ZeusTextStyles.label.copyWith(
                color: ZeusColors.brandCyan,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _details(BuildContext context, AppLocalizations l10n) => Material(
    color: ZeusColors.surfaceCard,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.go('/partner/finance'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          spacing: 6,
          children: [
            Text(
              l10n.partnerDetails,
              style: ZeusTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const ZeusIcon(ZeusIcons.chevronRight, size: 14),
          ],
        ),
      ),
    ),
  );
}

/// Grey line of a dark card.
class DarkCaption extends StatelessWidget {
  const DarkCaption(this.text, {this.color, super.key});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: ZeusTextStyles.caption.copyWith(
      color: color ?? const Color(0x99FFFFFF),
    ),
  );
}

/// The big number of a dark card, shrinks instead of wrapping.
class DarkAmount extends StatelessWidget {
  const DarkAmount(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      style: ZeusTextStyles.balance.copyWith(color: ZeusColors.surfaceCard),
    ),
  );
}
