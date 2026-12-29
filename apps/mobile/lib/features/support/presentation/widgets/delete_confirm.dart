import 'package:flutter/material.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Удалить сообщение?»; `true` only when confirmed.
Future<bool> confirmDelete(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final sure = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    backgroundColor: ZeusColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheet) => SafeArea(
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
