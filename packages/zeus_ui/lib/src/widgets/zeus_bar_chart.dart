import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

/// One bar of [ZeusBarChart]: [label] on the X axis, [tooltip] on hover.
class ZeusBar {
  const ZeusBar({
    required this.value,
    required this.label,
    required this.tooltip,
  });

  final num value;
  final String label;
  final String tooltip;
}

/// «График дохода» (373:8514): dark bars over grid lines, a dashed yellow
/// [average] with its label. [current] — the bar of «now», its label is bold.
/// X labels are thinned out when there are many bars.
class ZeusBarChart extends StatelessWidget {
  const ZeusBarChart({
    required this.bars,
    required this.axisLabel,
    this.average,
    this.averageLabel,
    this.current,
    this.height = 128,
    super.key,
  });

  final List<ZeusBar> bars;
  final String Function(num value) axisLabel;
  final num? average;
  final String? averageLabel;
  final int? current;

  /// Of the bars area, without the labels.
  final double height;

  static const _axisWidth = 60.0;

  /// Grid step: 1, 2 or 5 × 10ⁿ, at least a third of [max].
  static double gridStep(num max) {
    if (max <= 0) return 1;
    final raw = max / 3;
    final ten = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    return [1, 2, 5, 10].map((m) => m * ten).firstWhere((s) => s >= raw);
  }

  bool _labelled(int i) {
    final now = current;
    if (i == now || bars.length <= 12) return true;
    return i % (bars.length / 8).ceil() == 0 &&
        (now == null || (i - now).abs() > 1);
  }

  @override
  Widget build(BuildContext context) {
    final max = bars.fold<num>(0, (m, b) => math.max(m, b.value));
    final step = gridStep(max);
    final lines = math.max(1, (max / step).ceil());
    final top = step * lines;
    final avg = average;
    final small = ZeusTextStyles.captionSmall.copyWith(
      color: ZeusColors.textMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          // Half a label above the top line and below the bottom one.
          height: height + 16,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i <= lines; i++)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: height * i / lines,
                  height: 16,
                  child: _GridLine(label: axisLabel(step * i), style: small),
                ),
              Positioned(
                left: _axisWidth,
                right: 0,
                bottom: 8,
                height: height,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final bar in bars)
                      Expanded(
                        child: _Bar(bar: bar, share: bar.value / top),
                      ),
                  ],
                ),
              ),
              if (avg != null && avg > 0)
                Positioned(
                  left: _axisWidth,
                  right: 0,
                  bottom: 8 + height * avg / top,
                  child: IgnorePointer(child: _Average(label: averageLabel)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: _axisWidth),
          child: Row(
            children: [
              for (final (i, bar) in bars.indexed)
                Expanded(
                  child: SizedBox(
                    height: 16,
                    child: _labelled(i)
                        ? _XLabel(
                            bar.label,
                            style: i == current
                                ? small.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: ZeusColors.textPrimary,
                                  )
                                : small,
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GridLine extends StatelessWidget {
  const _GridLine({required this.label, required this.style});

  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: ZeusBarChart._axisWidth,
        child: Text(label, maxLines: 1, style: style),
      ),
      const Expanded(
        child: Divider(height: 1, color: ZeusColors.borderDefault),
      ),
    ],
  );
}

/// May be wider than its bar: the neighbours are left without labels.
class _XLabel extends StatelessWidget {
  const _XLabel(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => OverflowBox(
    minWidth: 0,
    maxWidth: double.infinity,
    child: Text(text, maxLines: 1, style: style),
  );
}

/// The whole column reacts to hover, not only the filled part.
class _Bar extends StatelessWidget {
  const _Bar({required this.bar, required this.share});

  final ZeusBar bar;
  final double share;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: bar.tooltip,
    preferBelow: false,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: ZeusColors.textPrimary,
      borderRadius: BorderRadius.circular(10),
    ),
    textStyle: ZeusTextStyles.caption.copyWith(color: ZeusColors.surfaceCard),
    child: FractionallySizedBox(
      alignment: Alignment.bottomCenter,
      widthFactor: 0.84,
      heightFactor: share,
      child: const DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xE6151616),
          borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ),
    ),
  );
}

class _Average extends StatelessWidget {
  const _Average({this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (text != null)
          Container(
            margin: const EdgeInsets.only(left: 4, bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: ZeusColors.statusEnergy,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              text,
              style: ZeusTextStyles.captionSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const CustomPaint(
          size: Size(double.infinity, 1.5),
          painter: _DashPainter(),
        ),
      ],
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = ZeusColors.statusEnergy;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, math.min(6, size.width - x), size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}
