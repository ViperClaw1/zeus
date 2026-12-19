import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/drawer_parts.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Статья» + «Сумма, ₸» + «Добавить». [onAdd] gets tiyn and answers whether
/// it was saved: the fields clear only then. Null — busy.
class OpexForm extends StatefulWidget {
  const OpexForm({required this.onAdd, super.key});

  final Future<bool> Function(String item, int amount)? onAdd;

  @override
  State<OpexForm> createState() => _OpexFormState();
}

class _OpexFormState extends State<OpexForm> {
  final _item = TextEditingController();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _item.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final add = widget.onAdd;
    final item = _item.text.trim();
    final amount = parseTenge(_amount.text);
    if (add == null || item.isEmpty || amount == null) return;
    if (await add(item, amount) && mounted) {
      setState(() {
        _item.clear();
        _amount.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final amount = parseTenge(_amount.text);
    final ready = _item.text.trim().isNotEmpty && amount != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              flex: 3,
              child: FinanceField(
                key: const Key('opex-item'),
                controller: _item,
                hint: l.opexItem,
                formatter: LengthLimitingTextInputFormatter(100),
                onChanged: () => setState(() {}),
                onSubmitted: _submit,
              ),
            ),
            Expanded(
              flex: 2,
              child: FinanceField(
                key: const Key('opex-amount'),
                controller: _amount,
                hint: l.opexAmount,
                formatter: FinanceField.amount,
                onChanged: () => setState(() {}),
                onSubmitted: _submit,
              ),
            ),
            ZeusAdminButton(
              label: l.opexAdd,
              onPressed: ready && widget.onAdd != null ? _submit : null,
            ),
          ],
        ),
        if (_amount.text.trim().isNotEmpty && amount == null)
          Text(
            l.opexAmountInvalid,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.statusError,
            ),
          ),
      ],
    );
  }
}
