import 'package:flutter/material.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Ввод сообщения» (217:7052): attach, the field, send (dimmed while empty).
/// A tap outside hides the keyboard; the buttons here count as inside, so it
/// stays open between messages. [editing] — the text of the own message
/// being changed: «Редактирование» over the field, no attach, ✕ cancels.
class ChatInput extends StatelessWidget {
  const ChatInput({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onAttach,
    required this.onTyping,
    this.editing,
    this.onCancelEdit,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final VoidCallback onTyping;
  final String? editing;
  final VoidCallback? onCancelEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final original = editing;
    return TextFieldTapRegion(
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
        decoration: BoxDecoration(
          color: ZeusColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (original != null)
              _EditingBar(text: original, onCancel: onCancelEdit),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (original == null)
                  IconButton(
                    onPressed: onAttach,
                    tooltip: l10n.supportPhoto,
                    icon: const ZeusIcon(ZeusIcons.attach, size: 24),
                  )
                else
                  const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: (_) => onTyping(),
                    onTapOutside: (_) => focusNode.unfocus(),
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
                _SendButton(controller: controller, onSend: onSend),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// «Редактирование» and the old text; ✕ — back to the draft.
class _EditingBar extends StatelessWidget {
  const _EditingBar({required this.text, required this.onCancel});

  final String text;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 0, 4),
    child: Row(
      children: [
        const ZeusIcon(ZeusIcons.edit, size: 18, color: ZeusColors.actionLink),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).supportEditing,
                style: ZeusTextStyles.captionSmall.copyWith(
                  color: ZeusColors.actionLink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZeusTextStyles.caption.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onCancel,
          tooltip: AppLocalizations.of(context).cancel,
          icon: const ZeusIcon(
            ZeusIcons.closeCircle,
            color: ZeusColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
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
                  label: AppLocalizations.of(context).supportSend,
                  child: const ZeusIcon(ZeusIcons.send, size: 24),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
