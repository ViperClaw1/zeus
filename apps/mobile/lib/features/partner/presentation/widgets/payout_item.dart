import 'package:flutter/material.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «154 300 ₸ · 17 ноября» with the payment order (496:23504). No screen of
/// its own: the API knows nothing more about a payout.
class PayoutItem extends StatelessWidget {
  const PayoutItem({required this.payout, super.key});

  final Payout payout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PartnerItem(
      icon: ZeusIcons.moneySend,
      iconColor: ZeusColors.statusSuccessText,
      title: '${formatTenge(payout.amount)} · ${l10n.dayMonth(payout.paidOn)}',
      subtitle: l10n.partnerPaymentOrder(payout.reference),
    );
  }
}
