import 'package:flutter/material.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

enum MessageAction { edit, delete }

Future<T?> _sheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      backgroundColor: ZeusColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: builder,
    );

/// A long press on an own message: «Изменить» (text without a photo only)
/// and «Удалить»; null — dismissed.
Future<MessageAction?> showMessageMenu(
  BuildContext context,
  SupportMessage message,
) {
  final l10n = AppLocalizations.of(context);
  final editable = message.text != null && !message.hasPhoto;
  return _sheet<MessageAction>(
    context,
    (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (editable)
              ListTile(
                leading: const ZeusIcon(
                  ZeusIcons.edit,
                  size: 24,
                  color: ZeusColors.textPrimary,
                ),
                title: Text(l10n.supportEdit, style: ZeusTextStyles.body),
                onTap: () => Navigator.of(sheet).pop(MessageAction.edit),
              ),
            ListTile(
              leading: const ZeusIcon(
                ZeusIcons.trash,
                size: 24,
                color: ZeusColors.statusError,
              ),
              title: Text(
                l10n.supportDelete,
                style: ZeusTextStyles.body.copyWith(
                  color: ZeusColors.statusError,
                ),
              ),
              onTap: () => Navigator.of(sheet).pop(MessageAction.delete),
            ),
          ],
        ),
      ),
    ),
  );
}

/// «Удалить сообщение?»; `true` only when confirmed.
Future<bool> confirmDelete(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final sure = await _sheet<bool>(
    context,
    (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(
              l10n.supportDeleteTitle,
              textAlign: TextAlign.center,
              style: ZeusTextStyles.heading2,
            ),
            Text(
              l10n.supportDeleteText,
              textAlign: TextAlign.center,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            ZeusButton(
              label: l10n.supportDelete,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            ZeusButton(
              label: l10n.cancel,
              type: ZeusButtonType.outline,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return sure ?? false;
}
