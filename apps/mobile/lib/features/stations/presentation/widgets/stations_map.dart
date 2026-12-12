import 'dart:async';

import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// The only file that knows the 2GIS SDK. Key: `assets/dgissdk.key`, not in
/// git — see docs/ci.md.
class StationsMap extends StatefulWidget {
  const StationsMap({
    required this.stations,
    required this.onStationTap,
    super.key,
  });

  final List<Station> stations;
  final ValueChanged<Station> onStationTap;

  @override
  State<StationsMap> createState() => _StationsMapState();
}

class _StationsMapState extends State<StationsMap> {
  static const _almaty = sdk.CameraPosition(
    point: sdk.GeoPoint(
      latitude: sdk.Latitude(43.238),
      longitude: sdk.Longitude(76.889),
    ),
    zoom: sdk.Zoom(11),
  );

  // Set once the key is read; the SDK caches the context per process.
  late sdk.Context _sdk;
  sdk.MapWidgetController? _controller;
  bool _failed = false;
  sdk.MapObjectManager? _manager;
  Map<StationMarker, sdk.Image> _icons = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    // The key goes in as a string: KeySource.fromAsset does not resolve
    // Flutter asset paths on Android ("Failed to open key file").
    // A missing or invalid key throws here; the map then shows an error
    // instead of a blank screen.
    try {
      final key = await rootBundle.loadString('assets/dgissdk.key');
      _sdk = sdk.DGis.initialize(
        keySource: sdk.KeySource.fromString(sdk.KeyFromString(key)),
      );
    } on Object catch (e, st) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: st));
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return;
    final controller = sdk.MapWidgetController(
      _sdk,
      controllerOptions: sdk.MapControllerOptions(
        position: _almaty,
        // Light only until the app has a dark theme; the default follows the OS.
        mapAppearance: sdk.MapAppearance.fixed(
          sdk.Fixed(sdk.MapTheme.defaultTheme),
        ),
      ),
    );
    setState(() => _controller = controller);
    final map = await controller.mapAsync;
    final loader = sdk.ImageLoader(_sdk);
    final icons = {
      for (final m in StationMarker.values)
        m: await loader.loadSVGFromAsset(
          'assets/markers/station_${m.name}.svg',
        ),
    };
    final cluster = await loader.loadSVGFromAsset('assets/markers/cluster.svg');
    if (!mounted) return;
    _icons = icons;
    _manager = sdk.MapObjectManager.withClustering(
      map,
      const sdk.LogicalPixel(80),
      const sdk.Zoom(15),
      _ClusterRenderer(cluster),
    );
    controller.addObjectTappedCallback(_onTap);
    _showStations();
  }

  @override
  void didUpdateWidget(StationsMap old) {
    super.didUpdateWidget(old);
    if (old.stations != widget.stations) _showStations();
  }

  void _showStations() {
    final manager = _manager;
    if (manager == null) return;
    final l10n = AppLocalizations.of(context);
    manager
      ..removeAll()
      ..addObjects([
        for (final s in widget.stations)
          sdk.Marker(
            sdk.MarkerOptions(
              position: sdk.GeoPointWithElevation(
                latitude: sdk.Latitude(s.lat),
                longitude: sdk.Longitude(s.lon),
              ),
              icon: _icons[s.marker],
              anchor: const sdk.Anchor(y: 1),
              iconWidth: const sdk.LogicalPixel(32),
              text: l10n.powerKw(s.maxPowerKw),
              userData: s.id,
            ),
          ),
      ]);
  }

  /// Moves the camera to [point] (current centre if null), zoom + [delta].
  void _zoom(double delta, [sdk.GeoPoint? point]) {
    final camera = _controller?.map?.camera;
    if (camera == null) return;
    camera.moveToCameraPosition(
      sdk.CameraPosition(
        point: point ?? camera.position.point,
        zoom: sdk.Zoom(camera.position.zoom.value + delta),
      ),
    );
  }

  void _onTap(sdk.RenderedObjectInfo info) {
    final object = info.item.item;
    if (object is sdk.SimpleClusterObject) {
      final p = object.position;
      return _zoom(
        2,
        sdk.GeoPoint(latitude: p.latitude, longitude: p.longitude),
      );
    }
    if (object is sdk.Marker) {
      final id = object.userData;
      for (final s in widget.stations) {
        if (s.id == id) return widget.onStationTap(s);
      }
    }
  }

  @override
  Widget build(BuildContext context) => _failed
      ? ErrorView(message: AppLocalizations.of(context).mapUnavailable)
      : switch (_controller) {
          final controller? => Stack(
            children: [
              sdk.MapWidget(sdkContext: _sdk, controller: controller),
              // Figma «Главная · зум»: right edge, above the bottom bar.
              Positioned(
                right: 16,
                bottom: 170,
                child: ZeusZoomControl(
                  onZoomIn: () => _zoom(1),
                  onZoomOut: () => _zoom(-1),
                ),
              ),
            ],
          ),
          null => const SizedBox.expand(),
        };
}

class _ClusterRenderer implements sdk.SimpleClusterRenderer {
  _ClusterRenderer(this._icon);

  final sdk.Image _icon;

  @override
  sdk.SimpleClusterOptions renderCluster(sdk.SimpleClusterObject cluster) =>
      sdk.SimpleClusterOptions(
        icon: _icon,
        text: '${cluster.objectCount}',
        iconWidth: const sdk.LogicalPixel(40),
        zIndex: const sdk.ZIndex(1),
      );
}
