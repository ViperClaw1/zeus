import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/live_balance.dart';
import 'package:zeus_mobile/app/profile/history_controller.dart';
import 'package:zeus_mobile/app/profile/profile_cards.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/app/widgets/failure_view.dart';
import 'package:zeus_mobile/app/widgets/receipt.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Кошелёк»: the balance and `GET /wallet/transactions`, next page when
/// scrolled to the end. No mockup: rows in the style of «История зарядок»
/// (`219:8515`). A charging line opens that session's summary.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(walletHistoryProvider);
    final data = history.valueOrNull;
    return ProfilePage(
      title: l10n.wallet,
      children: [
        BalanceCard(
          balance: ref.watch(liveBalanceProvider),
          onTopUp: () => context.push('/client/topup'),
        ),
        Text(l10n.walletOperations, style: ZeusTextStyles.heading3),
        if (data == null && history.hasError)
          FailureView(
            error: history.error!,
            onRetry: () => ref.invalidate(walletHistoryProvider),
          )
        else if (data == null)
          const Center(child: CircularProgressIndicator())
        else if (data.items.isEmpty)
          Center(child: Text(l10n.walletEmpty, style: ZeusTextStyles.body))
        else ...[
          for (final t in data.items) WalletRow(transaction: t),
          if (data.loadingMore)
            const Center(child: CircularProgressIndicator())
          else if (data.hasMore)
            LoadMoreTrigger(
              key: ValueKey(data.next),
              onShown: ref.read(walletHistoryProvider.notifier).loadMore,
            ),
        ],
      ],
    );
  }
}

/// One operation: icon by type, what it was, date, signed amount.
class WalletRow extends StatelessWidget {
  const WalletRow({required this.transaction, super.key});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = transaction;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final (icon, title) = switch (t.type) {
      WalletTransactionType.topup => (
        ZeusIcons.plus,
        switch (t.method) {
          TopupMethod.kaspi => l10n.opTopupKaspi,
          TopupMethod.card => l10n.opTopupCard,
          null => l10n.opTopup,
        },
      ),
      WalletTransactionType.charging => (ZeusIcons.bolt, l10n.opCharging),
      WalletTransactionType.refund => (ZeusIcons.refresh, l10n.opRefund),
      WalletTransactionType.adjustment => (
        ZeusIcons.settings,
        l10n.opAdjustment,
      ),
    };
    final income = t.amount > 0;
    final session = t.sessionId;
    return ProfileCard(
      radius: 16,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: session == null
            ? null
            : () => context.push('/client/session/$session'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZeusColors.textPrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ZeusIcon(icon, color: ZeusColors.brandCyan),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: ZeusTextStyles.label.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'd MMMM, HH:mm',
                        locale,
                      ).format(t.createdAt.toLocal()),
                      style: ZeusTextStyles.micro.copyWith(
                        color: ZeusColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${income ? '+' : '−'}${formatTenge(t.amount.abs())}',
                    style: ZeusTextStyles.label.copyWith(
                      fontWeight: FontWeight.w700,
                      color: income
                          ? ZeusColors.statusSuccessText
                          : ZeusColors.textPrimary,
                    ),
                  ),
                  if (t.receiptUrl case final url?) ...[
                    const SizedBox(height: 8),
                    ReceiptChip(url: url),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
