import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Я согласен с условиями использования» (Figma 134:2179). Only the box
/// gates «Далее» (spec auth); opening the terms neither checks nor requires
/// anything. Tapping the row toggles; tapping the link opens `/login/terms`.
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
      color: const Color(0xFF626D78),
      height: 17 / 12,
    );
    return Semantics(
      checked: value,
      child: GestureDetector(
        key: const Key('terms'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Row(
          children: [
            Container(
              key: const Key('termsBox'),
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: value ? ZeusColors.actionLink : null,
                borderRadius: BorderRadius.circular(5),
                border: value
                    ? null
                    : Border.all(color: ZeusColors.borderDefault, width: 1.5),
              ),
              child: value
                  ? const ZeusIcon(
                      ZeusIcons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 8),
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
      ),
    );
  }
}
