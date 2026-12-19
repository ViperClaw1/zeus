import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/finance/presentation/finance_controller.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/drawer_parts.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/payout_form.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// A partner's debt, requisites, «Записать выплату» and the history
/// (partner-mode.md). The money is moved by accounting in the bank; here the
/// transfer is only recorded. Not in Figma; looks like the station panels.
class PartnerPayoutsDrawer extends ConsumerStatefulWidget {
  const PartnerPayoutsDrawer({required this.partner, super.key});

  final PayoutPartner partner;

  static Future<void> show(BuildContext context, PayoutPartner partner) =>
      ZeusAdminDrawer.show(
        context,
        width: 560,
        child: PartnerPayoutsDrawer(partner: partner),
      );

  @override
  ConsumerState<PartnerPayoutsDrawer> createState() =>
      _PartnerPayoutsDrawerState();
}

class _PartnerPayoutsDrawerState extends ConsumerState<PartnerPayoutsDrawer> {
  bool _busy = false;
  AppFailure? _failure;

  String get _id => widget.partner.id;

  /// A record can't be taken back, so it is confirmed first. The history is
  /// re-read even after a failure: a request cut by the network may have been
  /// saved (a repeat is then refused by the order number).
  Future<bool> _record(Payout p) async {
    final l = AppLocalizations.of(context);
    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.walletMoney,
      title: l.recordPayoutTitle,
      message: l.recordPayoutText(
        widget.partner.name,
        formatTenge(p.amount, withTiyn: true),
        p.reference,
        l.dayDate(p.paidOn),
      ),
      confirmLabel: l.recordPayout,
      cancelLabel: l.cancel,
    );
    if (!confirmed || !mounted) return false;
    setState(() {
      _busy = true;
      _failure = null;
    });
    AppFailure? failure;
    try {
      await ref.read(financeRepositoryProvider).recordPayout(_id, p);
    } on AppFailure catch (f) {
      failure = f;
    }
    if (!mounted) return false;
    ref.invalidate(partnerPayoutsProvider(_id));
    try {
      await ref.read(partnerPayoutsProvider(_id).future);
    } on AppFailure {
      // The panel shows it with «Повторить».
    }
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _failure = failure;
    });
    return failure == null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(partnerPayoutsProvider(_id));
    final data = async.valueOrNull;
    final error = async.isLoading ? null : async.error;
    final failure = _failure;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          FinanceHeader(
            title: widget.partner.name,
            subtitle: l.stationsOf(widget.partner.stations),
          ),
          Expanded(
            child: error != null
                ? ErrorView(
                    message: AppFailure.from(error).message(l),
                    retryLabel: l.retry,
                    onRetry: () => ref.invalidate(partnerPayoutsProvider(_id)),
                  )
                : data == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    children: [
                      ValueLine(
                        l.owed,
                        formatTenge(data.owed, withTiyn: true),
                        strong: true,
                      ),
                      const SizedBox(height: 18),
                      _Requisites(partnerId: _id),
                      const SizedBox(height: 18),
                      Text(l.newPayout, style: ZeusTextStyles.heading3),
                      const SizedBox(height: 8),
                      if (data.owed > 0)
                        PayoutForm(
                          owed: data.owed,
                          onRecord: _busy ? null : _record,
                        )
                      else
                        _Note(l.nothingOwed),
                      if (failure != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            failure.message(l),
                            style: ZeusTextStyles.caption.copyWith(
                              color: ZeusColors.statusError,
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      Text(l.payoutsHistory, style: ZeusTextStyles.heading3),
                      const SizedBox(height: 8),
                      if (data.items.isEmpty) _Note(l.payoutsEmpty),
                      for (final p in data.items)
                        ValueLine(
                          l.payoutLine(l.dayDate(p.paidOn), p.reference),
                          formatTenge(p.amount, withTiyn: true),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Read-only: only the admin changes them, so that who pays can't swap the
/// account.
class _Requisites extends ConsumerWidget {
  const _Requisites({required this.partnerId});

  final String partnerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(partnerRequisitesProvider(partnerId));
    final r = async.valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.requisites, style: ZeusTextStyles.heading3),
        const SizedBox(height: 8),
        if (r == null)
          _Note(async.hasError ? l.requisitesFailed : '…')
        else if (r.bankAccount == null)
          _Note(l.requisitesEmpty)
        else ...[
          ValueLine(l.reqCompany, r.company ?? '—'),
          ValueLine(l.reqTaxId, r.taxId ?? '—'),
          ValueLine(l.reqBank, r.bankName ?? '—'),
          ValueLine(l.reqAccount, r.bankAccount!),
          ValueLine(l.reqContract, r.contractNumber ?? '—'),
        ],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: ZeusTextStyles.body.copyWith(color: ZeusColors.textSecondary),
  );
}
