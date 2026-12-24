import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/widgets/form_dialog.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Manual refund of a charge to the client's wallet (spec wallet-payments):
/// the amount (at most what is left) and the reason, both in the audit.
class RefundDialog extends ConsumerStatefulWidget {
  const RefundDialog({required this.userId, required this.charge, super.key});

  final String userId;
  final UserCharge charge;

  static Future<void> show(
    BuildContext context,
    String userId,
    UserCharge charge,
  ) => showDialog(
    context: context,
    builder: (_) => RefundDialog(userId: userId, charge: charge),
  );

  @override
  ConsumerState<RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends ConsumerState<RefundDialog> {
  late final _amount = TextEditingController(
    text: (widget.charge.refundable / 100)
        .toStringAsFixed(2)
        .replaceAll('.', ',')
        .replaceFirst(RegExp(r',00$'), ''),
  );
  final _reason = TextEditingController();

  /// One per dialog: a retry after a network error is the same refund.
  final String _key = uuidV4();

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit(int amount) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    await ref
        .read(usersRepositoryProvider)
        .refund(
          widget.charge.id,
          amount: amount,
          reason: _reason.text.trim(),
          key: _key,
        );
    ref
      ..invalidate(userChargesProvider(widget.userId))
      ..invalidate(userCardProvider(widget.userId));
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.refundDone(formatTenge(amount, withTiyn: true))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = widget.charge;
    final amount = parseTenge(_amount.text);
    final wrong = _amount.text.trim().isEmpty
        ? null
        : amount == null || amount <= 0
        ? l.opexAmountInvalid
        : amount > c.refundable
        ? l.refundTooMuch(formatTenge(c.refundable, withTiyn: true))
        : null;
    final ready =
        amount != null && wrong == null && _reason.text.trim().isNotEmpty;
    return FormDialog(
      width: 520,
      title: l.refundTitle,
      subtitle: [
        l.refundSubtitle(
          DateFormat('dd.MM.yyyy · HH:mm').format(c.startedAt),
          formatTenge(c.cost, withTiyn: true),
        ),
        if (c.refunded > 0)
          l.refundedAmount(formatTenge(c.refunded, withTiyn: true)),
      ].join(' · '),
      submitLabel: l.refundSubmit,
      confirm: () => ZeusConfirmDialog.show(
        context,
        icon: ZeusIcons.walletMoney,
        title: l.refundConfirmTitle,
        message: l.refundConfirmText(formatTenge(amount!, withTiyn: true)),
        confirmLabel: l.refundSubmit,
        cancelLabel: l.cancel,
      ),
      onSubmit: ready ? () => _submit(amount) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          LabeledField(
            label: l.refundAmount,
            error: wrong,
            child: AdminField(
              key: const Key('refund-amount'),
              controller: _amount,
              hint: l.opexAmount,
              formatter: AdminField.amount,
              onChanged: () => setState(() {}),
            ),
          ),
          LabeledField(
            label: l.refundReason,
            child: AdminField(
              key: const Key('refund-reason'),
              controller: _reason,
              hint: l.refundReasonHint,
              formatter: LengthLimitingTextInputFormatter(500),
              onChanged: () => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}
