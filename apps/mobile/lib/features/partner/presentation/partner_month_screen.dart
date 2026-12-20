import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_finance.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_card.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// How the share of a closed month came out, station by station. Takes the
/// place of «Выплата · По станциям» (496:23508): a payout is not tied to a
/// month, an accrual is.
class PartnerMonthScreen extends ConsumerWidget {
  const PartnerMonthScreen({required this.month, super.key});

  /// Its first day.
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PartnerPage(
      title: l10n.monthTitle(month),
      back: true,
      onRefresh: () => ref.refresh(partnerAccrualsProvider.future),
      children: [
        Loaded(
          value: ref.watch(partnerAccrualsProvider),
          onRetry: () => ref.invalidate(partnerAccrualsProvider),
          builder: (months) {
            final m = months.where((m) => m.month == month).firstOrNull;
            return m == null
                ? Text(l10n.partnerShareLater, style: ZeusTextStyles.body)
                : Column(
                    spacing: 12,
                    children: [
                      _total(l10n, m),
                      for (final s in m.stations) _station(l10n, s),
                    ],
                  );
          },
        ),
      ],
    );
  }

  Widget _total(AppLocalizations l10n, AccrualMonth m) => PartnerCard(
    dark: true,
    children: [
      DarkCaption(l10n.partnerShareFor(l10n.monthName(m.month))),
      DarkAmount(formatTenge(m.share)),
      DarkCaption(
        l10n.partnerMonthHint(formatTenge(m.revenue), formatTenge(m.opex)),
      ),
    ],
  );

  Widget _station(AppLocalizations l10n, StationAccrual s) => PartnerCard(
    title: s.number,
    children: [
      InfoRow(l10n.partnerRevenue, formatTenge(s.revenue)),
      for (final o in s.opex) InfoRow(o.item, formatTenge(-o.amount)),
      InfoRow(l10n.partnerShareBase, formatTenge(s.shareBase)),
      InfoRow(
        toBeginningOfSentenceCase(
          l10n.partnerShareRate(l10n.rates([?s.rateBp])),
        ),
        formatTenge(s.share),
        color: ZeusColors.statusSuccessText,
      ),
    ],
  );
}
