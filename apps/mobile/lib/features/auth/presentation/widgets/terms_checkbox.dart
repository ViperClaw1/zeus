import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Я согласен с условиями использования». Only the checkbox gates «Далее»
/// (spec auth); opening the terms neither checks nor requires anything.
/// Tapping the row toggles; tapping the link opens `/login/terms` only.
class TermsCheckbox extends StatelessWidget {
  const TermsCheckbox({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = ZeusTextStyles.caption.copyWith(
      color: ZeusColors.textSecondary,
    );
    return InkWell(
      key: const Key('terms'),
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: (v) => onChanged(v ?? false),
            activeColor: ZeusColors.actionLink,
          ),
          Expanded(
            child: Wrap(
              children: [
                Text(l10n.termsPrefix, style: style),
                GestureDetector(
                  key: const Key('termsLink'),
                  onTap: () => context.push('/login/terms'),
                  child: Text(
                    l10n.termsLink,
                    style: style.copyWith(color: ZeusColors.actionLink),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
