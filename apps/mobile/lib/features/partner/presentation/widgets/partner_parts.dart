import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Партнёр / Плитка» (458:1445) in a row: [selected] has the cyan frame.
class DarkTiles extends StatelessWidget {
  const DarkTiles({required this.tiles, this.selected, this.onTap, super.key});

  final List<({String value, String label})> tiles;
  final int? selected;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      for (final (i, t) in tiles.indexed)
        Expanded(
          child: Semantics(
            button: onTap != null,
            selected: i == selected,
            child: Material(
              color: ZeusColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: i == selected
                    ? const BorderSide(color: ZeusColors.brandCyan, width: 1.5)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap == null ? null : () => onTap!(i),
                child: _tile(t, cyan: i == selected),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _tile(({String value, String label}) t, {required bool cyan}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Column(
          spacing: 2,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                t.value,
                style: ZeusTextStyles.heading3.copyWith(
                  color: cyan ? ZeusColors.brandCyan : ZeusColors.surfaceCard,
                ),
              ),
            ),
            Text(
              t.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ZeusTextStyles.captionSmall.copyWith(
                color: cyan ? ZeusColors.brandCyan : const Color(0xB3FFFFFF),
              ),
            ),
          ],
        ),
      );
}

/// «День · Неделя · Месяц» (496:23476).
class Segments extends StatelessWidget {
  const Segments({
    required this.labels,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.surfaceCard,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        spacing: 4,
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(child: _segment(i, label, on: i == selected)),
        ],
      ),
    ),
  );

  Widget _segment(int i, String label, {required bool on}) => Semantics(
    button: true,
    selected: on,
    child: Material(
      color: on ? ZeusColors.textPrimary : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onChanged(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: ZeusTextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: on ? ZeusColors.surfaceCard : ZeusColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Card with rows (496:23305); [dark] — the black one with an amount.
class PartnerCard extends StatelessWidget {
  const PartnerCard({
    required this.children,
    this.title,
    this.trailing,
    this.dark = false,
    this.onTap,
    super.key,
  });

  final String? title;
  final Widget? trailing;
  final List<Widget> children;
  final bool dark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: dark ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            if (title case final text?)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(text, style: ZeusTextStyles.label)),
                    ?trailing,
                  ],
                ),
              ),
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// «Партнёр / Строка» (458:1462): a long value wraps.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {this.color, super.key});

  /// Without the colon.
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: 12,
    children: [
      Flexible(
        child: Text(
          '$label:',
          style: ZeusTextStyles.body.copyWith(
            fontSize: 13,
            height: 20 / 13,
            color: ZeusColors.textSecondary,
          ),
        ),
      ),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: ZeusTextStyles.body.copyWith(
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ),
    ],
  );
}

/// «Партнёр / Статус» (458:1446): a dot and a word on a tint.
class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {required this.color, this.tint, super.key});

  final String text;
  final Color color;
  final Color? tint;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: tint ?? color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(
          text,
          style: ZeusTextStyles.captionSmall.copyWith(
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    ),
  );
}
