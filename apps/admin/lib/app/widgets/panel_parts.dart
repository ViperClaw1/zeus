import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Title, subtitle and «Закрыть» of a side panel.
class PanelHeader extends StatelessWidget {
  const PanelHeader({required this.title, required this.subtitle, super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ZeusTextStyles.heading1,
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      ZeusAdminIconButton(
        icon: ZeusIcons.closeCircle,
        tooltip: AppLocalizations.of(context).close,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

/// Grey label, value on the right; [strong] — the result line.
class ValueLine extends StatelessWidget {
  const ValueLine(this.label, this.value, {this.strong = false, super.key});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            label,
            style: strong
                ? ZeusTextStyles.label
                : ZeusTextStyles.body.copyWith(color: ZeusColors.textSecondary),
          ),
        ),
        // Selectable: an account number is copied into the bank.
        Expanded(
          child: SelectableText(
            value,
            textAlign: TextAlign.end,
            style: strong ? ZeusTextStyles.heading3 : ZeusTextStyles.bodyMedium,
          ),
        ),
      ],
    ),
  );
}

/// Grey one-line input.
class AdminField extends StatelessWidget {
  const AdminField({
    required this.controller,
    required this.hint,
    this.formatter,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  /// Digits, spaces and the decimal separator, for `parseTenge`.
  static final amount = FilteringTextInputFormatter.allow(RegExp(r'[\d\s.,]'));

  final TextEditingController controller;
  final String hint;
  final TextInputFormatter? formatter;
  final VoidCallback? onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    inputFormatters: [?formatter],
    style: ZeusTextStyles.body,
    onChanged: (_) => onChanged?.call(),
    onSubmitted: (_) => onSubmitted?.call(),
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

/// White card: a title, one action, the content.
class TitledCard extends StatelessWidget {
  const TitledCard({
    required this.title,
    required this.child,
    this.action,
    super.key,
  });

  final String title;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) => AdminCard(
    radius: 20,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: ZeusTextStyles.heading3)),
              ?action,
            ],
          ),
          child,
        ],
      ),
    ),
  );
}

/// Grey one-line select, the pair of [AdminField].
class AdminDropdown<T> extends StatelessWidget {
  const AdminDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
    super.key,
  });

  final T value;
  final List<({T value, String label})> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: ZeusColors.surfaceInput,
      borderRadius: BorderRadius.circular(14),
    ),
    child: DropdownButton<T>(
      value: value,
      isExpanded: true,
      underline: const SizedBox.shrink(),
      icon: const ZeusIcon(ZeusIcons.arrowDown, size: 16),
      style: ZeusTextStyles.body.copyWith(color: ZeusColors.textPrimary),
      items: [
        for (final i in items)
          DropdownMenuItem(
            value: i.value,
            child: Text(i.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      // Null is a value too: «ZEUS», «Все партнёры».
      onChanged: (v) => onChanged(v as T),
    ),
  );
}
