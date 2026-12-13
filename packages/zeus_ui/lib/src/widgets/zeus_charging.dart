import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// Telemetry tile «Мощность» (Figma 217:5418): dark, radius 21, value 19
/// semibold white, a cyan 28 px icon with its glow, label 10 px.
class ZeusMetricTile extends StatelessWidget {
  const ZeusMetricTile({
    required this.value,
    required this.label,
    required this.icon,
    super.key,
  });

  final String value;
  final String label;
  final ZeusIcons icon;

  @override
  Widget build(BuildContext context) {
    final glyph = ZeusIcon(icon, size: 28, color: ZeusColors.brandCyan);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ZeusColors.textPrimary,
        borderRadius: BorderRadius.circular(21),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 13),
            blurRadius: 45,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ZeusTextStyles.heading2.copyWith(
                    fontSize: 19,
                    height: 27 / 19,
                    color: ZeusColors.surfaceCard,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              // The Figma drop shadow: cyan 55 %, blur 7, y 1.
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 1,
                    child: Opacity(
                      opacity: 0.55,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                        child: glyph,
                      ),
                    ),
                  ),
                  glyph,
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: ZeusTextStyles.micro.copyWith(color: ZeusColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Round gauge «68 % · Батарея» (217:5453), 159 px: a dark disc with a
/// cyan arc for [progress] (0..1, clamped) and the value inside.
class ZeusChargeGauge extends StatelessWidget {
  const ZeusChargeGauge({
    required this.progress,
    required this.value,
    required this.label,
    super.key,
  });

  final double progress;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 159,
    child: CustomPaint(
      painter: _GaugePainter(progress.clamp(0, 1)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: ZeusTextStyles.display.copyWith(
              fontSize: 35,
              height: 49 / 35,
              fontWeight: FontWeight.w600,
              color: ZeusColors.surfaceCard,
            ),
          ),
          Text(
            label,
            style: ZeusTextStyles.captionSmall.copyWith(
              color: ZeusColors.textMuted,
            ),
          ),
        ],
      ),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.progress);

  final double progress;

  static const _stroke = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 10.5; // the disc is 138 px in 159
    canvas
      ..drawCircle(center, radius, Paint()..color = ZeusColors.textPrimary)
      ..drawCircle(
        center,
        radius,
        Paint()
          ..color = const Color(0xFF1B303B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke,
      );
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = ZeusColors.brandCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.progress != progress;
}
