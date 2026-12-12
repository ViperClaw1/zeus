import 'package:flutter/widgets.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

/// Pin colour: «Свободна» / «Занята» / «Недоступна».
enum ZeusPinStatus {
  available(ZeusColors.brandCyan),
  busy(ZeusColors.pinBusy),
  offline(ZeusColors.pinOffline);

  const ZeusPinStatus(this.color);

  final Color color;
}

/// Station pin «Карта / Пин» (Figma 649:1447). [ZeusStationPin.detailed] —
/// street zoom: pill with [label], tail and the point (anchor: the point,
/// [pointOffset] above the bottom). [ZeusStationPin.compact] — a 34 px
/// circle with the bolt (anchor: centre). Painted without SVG so it renders
/// synchronously into a map marker image.
class ZeusStationPin extends StatelessWidget {
  const ZeusStationPin.detailed({
    required this.status,
    required String this.label,
    super.key,
  });

  const ZeusStationPin.compact({required this.status, super.key})
    : label = null;

  final ZeusPinStatus status;
  final String? label;

  /// Distance from the widget's bottom to the centre of the point.
  static const pointOffset = 7.0;

  bool get _offline => status == ZeusPinStatus.offline;

  Color get _fill => _offline ? ZeusColors.pinOffline : ZeusColors.textPrimary;

  Color get _boltColor => _offline ? ZeusColors.surfaceCard : status.color;

  List<BoxShadow> get _glow => [
    if (_offline)
      const BoxShadow(
        color: Color(0x2E000000),
        offset: Offset(0, 2),
        blurRadius: 4,
      )
    else
      BoxShadow(color: status.color.withAlpha(0x40), blurRadius: 8),
  ];

  @override
  Widget build(BuildContext context) {
    final text = label;
    if (text == null) {
      return Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _fill,
          shape: BoxShape.circle,
          border: Border.all(color: ZeusColors.surfaceCard, width: 2),
          boxShadow: _glow,
        ),
        child: ZeusBolt(color: _boltColor),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(10, 9, 12, 9),
          decoration: BoxDecoration(
            color: _fill,
            border: _offline ? null : Border.all(color: status.color),
            borderRadius: BorderRadius.circular(18),
            boxShadow: _glow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZeusBolt(color: _boltColor),
              const SizedBox(width: 5),
              Text(
                text,
                style: ZeusTextStyles.captionSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  color: ZeusColors.surfaceCard,
                ),
              ),
            ],
          ),
        ),
        CustomPaint(size: const Size(12, 7), painter: _Tail(_fill)),
        const SizedBox(height: 4),
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: status.color,
            shape: BoxShape.circle,
            border: Border.all(color: ZeusColors.surfaceCard, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x2E000000), blurRadius: 4),
            ],
          ),
        ),
      ],
    );
  }
}

/// Cluster pin: «12 / станций» in a dark 48 px circle with a cyan halo.
class ZeusClusterPin extends StatelessWidget {
  const ZeusClusterPin({
    required this.count,
    required this.caption,
    super.key,
  });

  final String count;
  final String caption;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: ZeusColors.textPrimary,
      shape: BoxShape.circle,
      border: Border.all(color: const Color(0x4745E0FF), width: 6),
      boxShadow: const [BoxShadow(color: Color(0x4D45E0FF), blurRadius: 9)],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          count,
          style: ZeusTextStyles.label.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1,
            color: ZeusColors.surfaceCard,
          ),
        ),
        Text(
          caption,
          style: ZeusTextStyles.micro.copyWith(
            fontSize: 8,
            fontWeight: FontWeight.w500,
            height: 1.2,
            color: ZeusColors.brandCyan,
          ),
        ),
      ],
    ),
  );
}

/// The bolt glyph of `ZeusIcons.bolt` as a path, 16 px.
class ZeusBolt extends StatelessWidget {
  const ZeusBolt({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size.square(16), painter: _Bolt(color));
}

class _Bolt extends CustomPainter {
  _Bolt(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // bolt.svg, viewBox 17×17.
    canvas.scale(size.width / 17);
    final path = Path()
      ..moveTo(9.917, 1.417)
      ..lineTo(3.542, 9.917)
      ..lineTo(7.792, 9.917)
      ..lineTo(7.083, 15.583)
      ..lineTo(13.458, 6.375)
      ..lineTo(9.208, 6.375)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Bolt old) => old.color != color;
}

/// Downward triangle under the pill.
class _Tail extends CustomPainter {
  _Tail(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Tail old) => old.color != color;
}
