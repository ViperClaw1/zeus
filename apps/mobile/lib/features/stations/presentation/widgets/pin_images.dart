import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// How stations look at a zoom level (Figma «Карта · масштабы», 649:1404):
/// ≥ 16 — pill with text, 14–15 — bolt circle, below — clusters.
enum PinLook { detailed, compact }

const detailedFromZoom = 16.0;

/// Clustering stops above this zoom (Figma: clusters on 11–13).
const clusterMaxZoom = 13.0;

PinLook pinLookAt(double zoom) =>
    zoom >= detailedFromZoom ? PinLook.detailed : PinLook.compact;

ZeusPinStatus pinStatus(Station s) => switch (s.marker) {
  StationMarker.available => ZeusPinStatus.available,
  StationMarker.busy => ZeusPinStatus.busy,
  StationMarker.offline => ZeusPinStatus.offline,
};

/// «2/4 • 120 кВт» free, «4/4 • занята» busy, «Недоступна» offline (docs/design.md, question 10).
String pinLabel(Station s, AppLocalizations l10n) => switch (s.marker) {
  StationMarker.available => l10n.pinLabel(
    s.availableConnectors,
    s.totalConnectors,
    s.maxPowerKw,
  ),
  StationMarker.busy => l10n.pinBusy(s.totalConnectors),
  StationMarker.offline => l10n.stationDown,
};

Widget stationPin(Station s, PinLook look, AppLocalizations l10n) =>
    switch (look) {
      PinLook.detailed => ZeusStationPin.detailed(
        status: pinStatus(s),
        label: pinLabel(s, l10n),
      ),
      PinLook.compact => ZeusStationPin.compact(status: pinStatus(s)),
    };

Widget clusterPin(int count, AppLocalizations l10n) => ZeusClusterPin(
  count: count > 99 ? '99+' : '$count',
  caption: l10n.stationsCaption(count),
);

/// A rendered pin: PNG bytes, physical size and logical width.
typedef PinPng = ({ByteData png, int width, int height, double logicalWidth});

/// Room around a pin for its glow: `toImage` cuts everything outside.
const pinGlow = 10.0;

/// Renders [pin] offscreen (no frame, no SDK) into a PNG with [pinGlow]
/// transparent padding. Pins draw synchronously (no SVG, no network), so one
/// layout + paint pass is enough.
Future<PinPng> renderPin(
  Widget pin, {
  required ui.FlutterView view,
  required double pixelRatio,
}) async {
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(const Size(400, 200)),
      devicePixelRatio: pixelRatio,
    ),
  );
  final pipeline = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final focus = FocusManager();
  final build = BuildOwner(focusManager: focus);
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(padding: const EdgeInsets.all(pinGlow), child: pin),
    ),
  ).attachToRenderTree(build);
  build
    ..buildScope(root)
    ..finalizeTree();
  pipeline
    ..flushLayout()
    ..flushCompositingBits()
    ..flushPaint();
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    return (
      png: png!,
      width: image.width,
      height: image.height,
      logicalWidth: boundary.size.width,
    );
  } finally {
    image.dispose();
    focus.dispose();
  }
}

/// Anchor of a detailed pin: its point; other pins: the centre.
double pinAnchorY(PinLook look, PinPng p, double pixelRatio) =>
    look == PinLook.detailed
    ? 1 - (pinGlow + ZeusStationPin.pointOffset) * pixelRatio / p.height
    : 0.5;
