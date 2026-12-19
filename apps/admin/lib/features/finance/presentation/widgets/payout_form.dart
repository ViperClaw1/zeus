import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/drawer_parts.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Amount, payment order number and the day of the transfer. [onRecord]
/// answers whether it was saved: the fields clear only then. Null — busy.
class PayoutForm extends StatefulWidget {
  const PayoutForm({required this.owed, required this.onRecord, super.key});

  /// Tiyn; a payout can't be larger.
  final int owed;
  final Future<bool> Function(Payout payout)? onRecord;

  @override
  State<PayoutForm> createState() => _PayoutFormState();
}

class _PayoutFormState extends State<PayoutForm> {
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  DateTime _paidOn = _today();

  static DateTime _today() {
    final now = almatyTime(DateTime.now());
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  /// What is typed, or null while it can't be sent.
  Payout? get _payout {
    final amount = parseTenge(_amount.text);
    final reference = _reference.text.trim();
    return amount == null || amount > widget.owed || reference.isEmpty
        ? null
        : Payout(amount: amount, reference: reference, paidOn: _paidOn);
  }

  Future<void> _pickDay() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _paidOn,
      firstDate: DateTime(2026),
      lastDate: _today(),
    );
    if (day != null && mounted) setState(() => _paidOn = day);
  }

  Future<void> _submit() async {
    final payout = _payout;
    final record = widget.onRecord;
    if (payout == null || record == null) return;
    if (await record(payout) && mounted) {
      setState(() {
        _amount.clear();
        _reference.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final amount = parseTenge(_amount.text);
    final wrong = _amount.text.trim().isEmpty
        ? null
        : amount == null
        ? l.opexAmountInvalid
        : amount > widget.owed
        ? l.errorPayoutExceedsOwed
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FinanceField(
                key: const Key('payout-amount'),
                controller: _amount,
                hint: l.opexAmount,
                formatter: FinanceField.amount,
                onChanged: () => setState(() {}),
                onSubmitted: _submit,
              ),
            ),
            Expanded(
              child: FinanceField(
                key: const Key('payout-reference'),
                controller: _reference,
                hint: l.payoutReference,
                formatter: LengthLimitingTextInputFormatter(50),
                onChanged: () => setState(() {}),
                onSubmitted: _submit,
              ),
            ),
          ],
        ),
        if (wrong != null)
          Text(
            wrong,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.statusError,
            ),
          ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: ZeusAdminButton(
                key: const Key('payout-day'),
                label: l.paidOn(l.dayDate(_paidOn)),
                icon: ZeusIcons.calendar,
                type: ZeusAdminButtonType.secondary,
                onPressed: _pickDay,
              ),
            ),
            Expanded(
              child: ZeusAdminButton(
                label: l.recordPayout,
                onPressed: _payout == null || widget.onRecord == null
                    ? null
                    : _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
