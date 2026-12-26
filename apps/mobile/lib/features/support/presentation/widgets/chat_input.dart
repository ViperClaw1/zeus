import 'package:flutter/material.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Ввод сообщения» (217:7052): attach, the field, send (dimmed while empty).
/// A tap outside hides the keyboard; the buttons here count as inside, so it
/// stays open between messages.
class ChatInput extends StatelessWidget {
  const ChatInput({
    required this.controller,
    required this.onSend,
    required this.onAttach,
    required this.onTyping,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onTyping;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFieldTapRegion(
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
        decoration: BoxDecoration(
          color: ZeusColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              onPressed: onAttach,
              tooltip: l10n.supportPhoto,
              icon: const ZeusIcon(ZeusIcons.attach, size: 24),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: (_) => onTyping(),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                minLines: 1,
                maxLines: 5,
                maxLength: 4000,
                textCapitalization: TextCapitalization.sentences,
                style: ZeusTextStyles.body,
                decoration: InputDecoration(
                  hintText: l10n.supportInputHint,
                  hintStyle: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                  counterText: '',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) {
                final empty = value.text.trim().isEmpty;
                return Opacity(
                  opacity: empty ? 0.35 : 1,
                  child: Material(
                    color: ZeusColors.textPrimary,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: empty ? null : onSend,
                      child: SizedBox.square(
                        dimension: 42,
                        child: Center(
                          child: Semantics(
                            button: true,
                            label: l10n.supportSend,
                            child: const ZeusIcon(ZeusIcons.send, size: 24),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
