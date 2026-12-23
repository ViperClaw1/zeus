import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_admin_controls.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// Status tab above a table (655:17092): selected — dark with a cyan
/// counter, otherwise grey. [count] null — no counter (08 Настройки).
class ZeusTabChip extends StatelessWidget {
  const ZeusTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    super.key,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = selected
        ? ZeusColors.textPrimary
        : ZeusColors.surfaceInput;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: selected
                    ? ZeusTextStyles.label.copyWith(
                        color: ZeusColors.surfaceCard,
                      )
                    : ZeusTextStyles.bodyMedium,
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? ZeusColors.brandCyan : background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: ZeusTextStyles.captionSmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: ZeusColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Table footer (655:17316): [caption] on the left, ← pages → on the right;
/// past 7 pages — the first, the last and the neighbours, «…» between.
/// [page] is 0-based.
class ZeusPagination extends StatelessWidget {
  const ZeusPagination({
    required this.caption,
    required this.page,
    required this.pageCount,
    required this.onPage,
    required this.previousTooltip,
    required this.nextTooltip,
    super.key,
  });

  final String caption;
  final int page;
  final int pageCount;
  final ValueChanged<int> onPage;
  final String previousTooltip;
  final String nextTooltip;

  List<int> get _shown => [
    for (var i = 0; i < pageCount; i++)
      if (pageCount <= 7 ||
          i == 0 ||
          i == pageCount - 1 ||
          (i - page).abs() <= 1)
        i,
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final text = Text(
        caption,
        style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary),
      );
      // A phone: «‹ 3 / 12 ›» under the caption, no page buttons.
      if (box.maxWidth < 480) {
        return Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              text,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 12,
                children: [
                  ZeusAdminIconButton(
                    icon: ZeusIcons.arrowLeft,
                    tooltip: previousTooltip,
                    onPressed: page > 0 ? () => onPage(page - 1) : null,
                  ),
                  Text('${page + 1} / $pageCount', style: ZeusTextStyles.label),
                  ZeusAdminIconButton(
                    icon: ZeusIcons.arrowRight,
                    tooltip: nextTooltip,
                    onPressed: page < pageCount - 1
                        ? () => onPage(page + 1)
                        : null,
                  ),
                ],
              ),
            ],
          ),
        );
      }
      return _wide(text);
    },
  );

  Widget _wide(Widget text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Row(
        children: [
          Expanded(child: text),
          ZeusAdminIconButton(
            icon: ZeusIcons.arrowLeft,
            tooltip: previousTooltip,
            onPressed: page > 0 ? () => onPage(page - 1) : null,
          ),
          for (final i in _shown) ...[
            if (i > 0 && !_shown.contains(i - 1))
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text('…'),
              ),
            const SizedBox(width: 8),
            _PageButton(
              number: i + 1,
              selected: i == page,
              onTap: () => onPage(i),
            ),
          ],
          const SizedBox(width: 8),
          ZeusAdminIconButton(
            icon: ZeusIcons.arrowRight,
            tooltip: nextTooltip,
            onPressed: page < pageCount - 1 ? () => onPage(page + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceInput,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minWidth: 34, minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        child: Text(
          '$number',
          style: ZeusTextStyles.label.copyWith(
            color: selected ? ZeusColors.surfaceCard : ZeusColors.textPrimary,
          ),
        ),
      ),
    ),
  );
}

/// Topbar search (340:1737): white, 340 px, search icon, muted hint.
class ZeusAdminSearchField extends StatelessWidget {
  const ZeusAdminSearchField({
    required this.hint,
    required this.onChanged,
    super.key,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 340,
      child: TextField(
        onChanged: onChanged,
        style: ZeusTextStyles.body,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: ZeusTextStyles.body.copyWith(color: ZeusColors.textMuted),
          filled: true,
          fillColor: ZeusColors.surfaceCard,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 16, right: 10),
            child: ZeusIcon(ZeusIcons.search, color: ZeusColors.textMuted),
          ),
          prefixIconConstraints: const BoxConstraints(),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
