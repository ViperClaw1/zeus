import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// The glowing dot running up the cable to the car while charging (Figma
/// «ZEUS — Анимация зарядки», `562:1208`, frames «Loop A–E»). Fills the car
/// photo (`assets/charging/car.jpg`); the path is in fractions of it. The
/// simplified MVP animation (plan §7): this loop and the gauge counting up,
/// no staged intro. Off when the system asks to reduce motion.
class EnergyPulse extends StatefulWidget {
  const EnergyPulse({super.key});

  /// Along the cable, from the floor to the plug in the car.
  static const List<Offset> path = [
    Offset(0.263, 0.892),
    Offset(0.256, 0.772),
    Offset(0.263, 0.652),
    Offset(0.276, 0.515),
    Offset(0.308, 0.420),
  ];

  /// Where the dot is at [t] in 0..1 along [path].
  static Offset at(double t) {
    final segments = path.length - 1;
    final x = t.clamp(0.0, 1.0) * segments;
    final i = x.floor().clamp(0, segments - 1);
    return Offset.lerp(path[i], path[i + 1], x - i.toDouble())!;
  }

  @override
  State<EnergyPulse> createState() => _EnergyPulseState();
}

class _EnergyPulseState extends State<EnergyPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.stop();
    } else if (!_run.isAnimating) {
      _run.repeat();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox();
    return LayoutBuilder(
      builder: (_, box) => AnimatedBuilder(
        animation: _run,
        builder: (_, _) {
          final t = _run.value;
          final p = EnergyPulse.at(t);
          // Fades in at the floor and out at the plug.
          final fade = lerpDouble(0, 1, (t < 0.5 ? t : 1 - t) * 4)!;
          return Stack(
            children: [
              Positioned(
                left: p.dx * box.maxWidth - 5,
                top: p.dy * box.maxHeight - 5,
                child: Opacity(opacity: fade.clamp(0, 1), child: const _Dot()),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 10 px, #D9FAFF with a cyan glow (Figma «Energy pulse»).
class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: const Color(0xFFD9FAFF),
      boxShadow: [
        BoxShadow(
          color: ZeusColors.brandCyan.withValues(alpha: 0.95),
          blurRadius: 10,
          spreadRadius: 3,
        ),
      ],
    ),
  );
}
