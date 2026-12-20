import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «+8% к прошлому дню»: green, or red when [down].
class TrendPill extends StatelessWidget {
  const TrendPill({required this.text, required this.down, super.key});

  final String text;
  final bool down;

  @override
  Widget build(BuildContext context) {
    final color = down ? ZeusColors.statusError : ZeusColors.statusSuccessText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: ZeusTextStyles.caption.copyWith(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

/// Grey caption over a number, at the right of a chart header.
class StatFact extends StatelessWidget {
  const StatFact({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        label,
        style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textMuted),
      ),
      Text(value, style: ZeusTextStyles.label),
    ],
  );
}
