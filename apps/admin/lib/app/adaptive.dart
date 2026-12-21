import 'package:flutter/material.dart';

/// Window widths of the admin (admin-panel.md, «Адаптив»): desktop from
/// 1024 px, a tablet below (the sidebar slides out, the page scrolls as a
/// whole), a phone below 600 px (narrow paddings). The minimum is 320 px.
abstract final class Adaptive {
  static const desktop = 1024.0;
  static const phone = 600.0;

  static double _width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isDesktop(BuildContext context) => _width(context) >= desktop;
  static bool isPhone(BuildContext context) => _width(context) < phone;

  /// Left and right of the topbar and the page.
  static double padding(BuildContext context) => isPhone(context)
      ? 16
      : isDesktop(context)
      ? 40
      : 24;
}

/// A section page: [header] (KPI, tabs), then [body].
/// Desktop: [body] fills the rest and scrolls inside (lists there use
/// `shrinkWrap: !Adaptive.isDesktop`). Narrower: one scroll for the page.
class AdminPage extends StatelessWidget {
  const AdminPage({required this.body, this.header = const [], super.key});

  final List<Widget> header;
  final Widget body;

  @override
  Widget build(BuildContext context) => Adaptive.isDesktop(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...header,
            Expanded(child: body),
          ],
        )
      : ListView(children: [...header, body]);
}

/// Equal tiles (KPI, role cards) in rows: as many in a row as fit at
/// [minTileWidth], all in one row if they fit. [gap] — between tiles.
class TileGrid extends StatelessWidget {
  const TileGrid({
    required this.tiles,
    this.gap = 20,
    this.minTileWidth = 180,
    super.key,
  });

  final List<Widget> tiles;
  final double gap;
  final double minTileWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final fit = ((box.maxWidth + gap) ~/ (minTileWidth + gap)).clamp(
        1,
        tiles.length,
      );
      // Balanced rows: 5 tiles that fit 4 a row go 3 + 2, not 4 + 1.
      final rows = (tiles.length / fit).ceil();
      final perRow = (tiles.length / rows).ceil();
      return Column(
        spacing: gap,
        children: [
          for (var i = 0; i < tiles.length; i += perRow)
            // Equal heights: a tile without a trend line is lower.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  for (var j = i; j < i + perRow; j++)
                    Expanded(
                      child: j < tiles.length ? tiles[j] : const SizedBox(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// [main] and a [width]-wide [side] column next to it; with less than 560 px
/// left for [main] they stack, [side] first if [sideFirst].
class SideColumn extends StatelessWidget {
  const SideColumn({
    required this.width,
    required this.main,
    required this.side,
    this.sideFirst = false,
    super.key,
  });

  final double width;
  final List<Widget> main;
  final List<Widget> side;
  final bool sideFirst;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: children,
      );
      // The main column keeps at least 560 px next to the side one.
      if (box.maxWidth < width + 20 + 560) {
        return column(sideFirst ? [...side, ...main] : [...main, ...side]);
      }
      final columns = [
        Expanded(child: column(main)),
        SizedBox(width: width, child: column(side)),
      ];
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: sideFirst ? columns.reversed.toList() : columns,
      );
    },
  );
}
