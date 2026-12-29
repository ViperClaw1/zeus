import 'package:flutter/material.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// The icons of a held message: edit (null [onEdit] — a photo, no icon) and
/// delete. A touch outside of them calls [onDismiss].
class MessageActions extends StatelessWidget {
  const MessageActions({
    required this.onEdit,
    required this.onDelete,
    required this.onDismiss,
    super.key,
  });

  final VoidCallback? onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TapRegion(
      onTapOutside: (_) => onDismiss(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              tooltip: l10n.supportEdit,
              icon: const ZeusIcon(
                ZeusIcons.edit,
                size: 22,
                color: ZeusColors.surfaceCard,
              ),
            ),
          IconButton(
            onPressed: onDelete,
            tooltip: l10n.supportDelete,
            icon: const ZeusIcon(
              ZeusIcons.trash,
              size: 22,
              color: ZeusColors.statusError,
            ),
          ),
        ],
      ),
    );
  }
}
