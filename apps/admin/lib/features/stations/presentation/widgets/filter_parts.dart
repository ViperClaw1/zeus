import 'package:flutter/material.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Partner select under the owner chips: «Все партнёры» or one of them.
class FilterPartnerPicker extends StatelessWidget {
  const FilterPartnerPicker({
    required this.partners,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<({String id, String name, int stations})> partners;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdminDropdown<String?>(
      value: value,
      items: [
        (value: null, label: l.allPartners),
        for (final p in partners)
          (value: p.id, label: l.partnerStations(p.name, p.stations)),
      ],
      onChanged: onChanged,
    );
  }
}

/// A titled switch with an optional grey hint under the title.
class FilterSwitchRow extends StatelessWidget {
  const FilterSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final String title;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      spacing: 10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ZeusTextStyles.bodyMedium.copyWith(fontSize: 14),
              ),
              if (hint case final hint?)
                Text(
                  hint,
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        ZeusAdminSwitch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

/// «Сбросить» and «Показать N станций» under a rule.
class FilterFooter extends StatelessWidget {
  const FilterFooter({
    required this.shown,
    required this.onClear,
    required this.onApply,
    super.key,
  });

  final int shown;
  final VoidCallback onClear;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      spacing: 20,
      children: [
        const Divider(height: 1, color: ZeusColors.borderDefault),
        Row(
          spacing: 10,
          children: [
            ZeusAdminButton(
              label: l.resetFilters,
              type: ZeusAdminButtonType.secondary,
              onPressed: onClear,
            ),
            Expanded(
              child: ZeusAdminButton(
                label: l.showStations(shown),
                onPressed: onApply,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
