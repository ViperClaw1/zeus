import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Six code cells (356:3923). One invisible [TextField] over the row takes
/// typing, paste and browser autofill; the cells only draw its text.
/// Filled cell — white with a border, current — dark border, empty — grey.
class CodeBoxes extends StatelessWidget {
  const CodeBoxes({
    required this.controller,
    required this.onChanged,
    this.error = false,
    this.length = 6,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool error;
  final int length;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => Row(
            children: [
              for (var i = 0; i < length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: _cell(value.text, i)),
              ],
            ],
          ),
        ),
        Positioned.fill(
          child: TextField(
            key: const Key('code'),
            controller: controller,
            autofocus: true,
            showCursor: false,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            style: const TextStyle(color: Colors.transparent),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(length),
            ],
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              counterText: '',
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _cell(String text, int i) {
    final filled = i < text.length;
    final current = i == text.length;
    final border = error
        ? ZeusColors.statusError
        : current
        ? ZeusColors.textPrimary
        : filled
        ? ZeusColors.borderDefault
        : Colors.transparent;
    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled || current
            ? ZeusColors.surfaceCard
            : ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Text(
        filled ? text[i] : '',
        style: ZeusTextStyles.heading1.copyWith(
          fontWeight: FontWeight.w400,
          color: error ? ZeusColors.statusError : ZeusColors.textPrimary,
        ),
      ),
    );
  }
}
