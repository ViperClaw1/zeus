import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
              child: _Field(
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
              child: _Field(
                key: const Key('opex-amount'),
                controller: _amount,
                hint: l.opexAmount,
                formatter: FilteringTextInputFormatter.allow(
                  RegExp(r'[\d\s.,]'),
                ),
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

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.formatter,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputFormatter formatter;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    inputFormatters: [formatter],
    style: ZeusTextStyles.body,
    onChanged: (_) => onChanged(),
    onSubmitted: (_) => onSubmitted(),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: ZeusTextStyles.body.copyWith(color: ZeusColors.textMuted),
      filled: true,
      fillColor: ZeusColors.surfaceInput,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
