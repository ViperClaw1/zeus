import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/users/data/partners_repository.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_dialog.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Company, bank account and contract of a partner, saved as a whole.
/// Not in Figma; looks like «Новый пользователь».
class PartnerFormDialog extends ConsumerStatefulWidget {
  const PartnerFormDialog({
    required this.partnerId,
    required this.profile,
    super.key,
  });

  final String partnerId;
  final PartnerProfile profile;

  static Future<void> show(
    BuildContext context, {
    required String partnerId,
    required PartnerProfile profile,
  }) => showDialog(
    context: context,
    builder: (_) => PartnerFormDialog(partnerId: partnerId, profile: profile),
  );

  @override
  ConsumerState<PartnerFormDialog> createState() => _PartnerFormDialogState();
}

class _PartnerFormDialogState extends ConsumerState<PartnerFormDialog> {
  late final PartnerDetails? _was = widget.profile.details;
  late final _company = TextEditingController(text: widget.profile.name);
  late final _taxId = TextEditingController(text: _was?.taxId);
  late final _contact = TextEditingController(text: _was?.contactName);
  late final _email = TextEditingController(text: _was?.email);
  late final _bank = TextEditingController(text: _was?.bankName);
  late final _account = TextEditingController(text: _was?.bankAccount);
  late final _number = TextEditingController(text: _was?.contractNumber);
  late DateTime? _from = _was?.contractFrom;
  late DateTime? _to = _was?.contractTo;

  @override
  void dispose() {
    for (final c in [
      _company,
      _taxId,
      _contact,
      _email,
      _bank,
      _account,
      _number,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _datesWrong => switch ((_from, _to)) {
    (final from?, final to?) => to.isBefore(from),
    _ => false,
  };

  /// What is typed, or null while it can't be sent.
  PartnerDetails? get _details {
    final from = _from;
    if (from == null || _datesWrong) return null;
    String? optional(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final d = PartnerDetails(
      company: _company.text.trim(),
      taxId: _taxId.text.trim(),
      contactName: optional(_contact),
      email: optional(_email),
      bankName: _bank.text.trim(),
      bankAccount: PartnerDetails.account(_account.text),
      contractNumber: _number.text.trim(),
      contractFrom: from,
      contractTo: _to,
    );
    final ready =
        d.company.isNotEmpty &&
        d.bankName.isNotEmpty &&
        d.contractNumber.isNotEmpty &&
        PartnerDetails.validTaxId(d.taxId) &&
        PartnerDetails.validAccount(d.bankAccount) &&
        (d.email == null || PartnerDetails.validEmail(d.email!));
    return ready ? d : null;
  }

  Future<void> _pick(DateTime? initial, ValueChanged<DateTime> onPick) async {
    final day = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (day != null && mounted) setState(() => onPick(day));
  }

  /// [invalid] shows once something is typed and [valid] refuses it.
  Widget _field(
    String key,
    String label,
    TextEditingController controller, {
    int max = 200,
    bool Function(String)? valid,
    String invalid = '',
  }) {
    final text = controller.text.trim();
    return LabeledField(
      label: label,
      error: text.isEmpty || (valid?.call(text) ?? true) ? null : invalid,
      child: AdminField(
        key: Key(key),
        controller: controller,
        hint: '',
        formatter: LengthLimitingTextInputFormatter(max),
        onChanged: () => setState(() {}),
      ),
    );
  }

  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Expanded(child: a),
      Expanded(child: b),
    ],
  );

  Widget _day(String key, String label, VoidCallback onPressed) =>
      ZeusAdminButton(
        key: Key(key),
        label: label,
        icon: ZeusIcons.calendar,
        type: ZeusAdminButtonType.secondary,
        onPressed: onPressed,
      );

  Widget _contractDays(AppLocalizations l) => _pair(
    LabeledField(
      label: l.contractFrom,
      child: _day(
        'contract-from',
        _from == null ? l.pickDate : l.dayDate(_from!),
        () => _pick(_from, (d) => _from = d),
      ),
    ),
    LabeledField(
      label: l.contractTo,
      error: _datesWrong ? l.contractToInvalid : null,
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: _day(
              'contract-to',
              _to == null ? l.contractOpenEnded : l.dayDate(_to!),
              () => _pick(_to ?? _from, (d) => _to = d),
            ),
          ),
          if (_to != null)
            ZeusAdminIconButton(
              icon: ZeusIcons.closeCircle,
              tooltip: l.makeOpenEnded,
              onPressed: () => setState(() => _to = null),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final details = _details;
    return UserDialog(
      title: l.partnerReqTitle,
      subtitle: l.partnerReqHint,
      submitLabel: l.save,
      onSubmit: details == null
          ? null
          : () => ref
                .read(partnersRepositoryProvider)
                .saveDetails(widget.partnerId, details),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          _pair(
            _field('company', l.reqCompany, _company),
            _field(
              'tax-id',
              l.reqTaxId,
              _taxId,
              valid: PartnerDetails.validTaxId,
              invalid: l.taxIdInvalid,
            ),
          ),
          _pair(
            _field('contact', l.reqContact, _contact),
            _field(
              'email',
              l.reqEmail,
              _email,
              valid: PartnerDetails.validEmail,
              invalid: l.emailInvalid,
            ),
          ),
          _pair(
            _field('bank', l.reqBank, _bank),
            _field(
              'account',
              l.reqAccount,
              _account,
              valid: (s) =>
                  PartnerDetails.validAccount(PartnerDetails.account(s)),
              invalid: l.accountInvalid,
            ),
          ),
          _field('contract', l.reqContractNumber, _number, max: 50),
          _contractDays(l),
        ],
      ),
    );
  }
}
