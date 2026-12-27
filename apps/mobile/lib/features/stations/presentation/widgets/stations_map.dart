import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/map_controls.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/pin_images.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

part 'stations_map_pins.dart';

/// Lets the screen move the map: the nearest station card flies to it.
class StationsMapController {
  _StationsMapState? _map;

  void focus(Station s) => _map?._focus(s);
}

/// The only library that knows the 2GIS SDK (with its part
/// `stations_map_pins.dart`). Key: `assets/dgissdk.key`, not in
/// git — see docs/ci.md.
class StationsMap extends StatefulWidget {
  const StationsMap({
    required this.stations,
    required this.onStationTap,
    required this.myLocation,
    required this.onLocate,
    required this.controller,
    super.key,
  });

  final StationsMapController controller;

  final List<Station> stations;
  final ValueChanged<Station> onStationTap;

  /// Non-null once location is granted: the map then shows the blue dot.
  final LatLon? myLocation;

  /// «Моё местоположение» tap: asks for the position, the map flies there.
  final Future<LatLon?> Function() onLocate;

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
  StreamSubscription<sdk.CameraChange>? _camera;
  late ui.FlutterView _view;
  late double _ratio;

  /// Rendered pins by look + status + label; clusters by count.
  final _pins = <String, Future<_Pin>>{};
  final _clusters = <int, sdk.Image>{};
  PinLook _look = pinLookAt(_almaty.zoom.value);

  /// Bumped by every redraw; a slower, older one drops its result.
  int _generation = 0;
  bool _dotShown = false;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    widget.controller._map = this;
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
    _view = View.of(context);
    _ratio = MediaQuery.devicePixelRatioOf(context);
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
    if (!mounted) return;
    _manager = sdk.MapObjectManager.withClustering(
      map,
      const sdk.LogicalPixel(80),
      const sdk.Zoom(clusterMaxZoom),
      _ClusterRenderer(_clusters),
    );
    controller.addObjectTappedCallback(_onTap);
    // Redraw only when the zoom crosses a look threshold, not every frame.
    _camera = map.camera.changed.listen((_) {
      final look = pinLookAt(map.camera.position.zoom.value);
      if (look == _look) return;
      _look = look;
      unawaited(_showStations());
    });
    unawaited(_showStations());
    _showMyLocation();
  }

  /// The SDK tracks the position itself once told the permission is given.
  void _showMyLocation() {
    final map = _controller?.map;
    if (_dotShown || widget.myLocation == null || map == null) return;
    _dotShown = true;
    sdk.LocationService(_sdk).onPermissionGranted();
    map.addSource(sdk.MyLocationMapObjectSource(_sdk));
  }

  Future<void> _locate() async {
    final me = await widget.onLocate();
    if (me == null || !mounted) return;
    _move(
      (z) => max(z, 15),
      sdk.GeoPoint(
        latitude: sdk.Latitude(me.lat),
        longitude: sdk.Longitude(me.lon),
      ),
    );
  }

  void _focus(Station s) => _move(
    (z) => max(z, detailedFromZoom),
    sdk.GeoPoint(
      latitude: sdk.Latitude(s.lat),
      longitude: sdk.Longitude(s.lon),
    ),
  );

  @override
  void dispose() {
    widget.controller._map = null;
    unawaited(_camera?.cancel());
    super.dispose();
  }

  /// Pins are pictures with text: a new language needs new ones.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_locale != null && _locale != locale) {
      _pins.clear();
      _clusters.clear();
      unawaited(_showStations());
    }
    _locale = locale;
  }

  @override
  void didUpdateWidget(StationsMap old) {
    super.didUpdateWidget(old);
    if (old.stations != widget.stations) unawaited(_showStations());
    _showMyLocation();
  }

  /// Camera to [point] (default: stays) with zoom [zoom](current).
  void _move(double Function(double) zoom, [sdk.GeoPoint? point]) {
    final camera = _controller?.map?.camera;
    if (camera == null) return;
    final now = camera.position;
    camera.moveToCameraPosition(
      sdk.CameraPosition(
        point: point ?? now.point,
        zoom: sdk.Zoom(zoom(now.zoom.value)),
      ),
    );
  }

  void _onTap(sdk.RenderedObjectInfo info) {
    final object = info.item.item;
    if (object is sdk.SimpleClusterObject) {
      final camera = _controller?.map?.camera;
      if (camera == null) return;
      // Fit the cluster's stations, clear of the header and the bottom bar
      // (logical px → physical). A fixed zoom step overshoots spread-out
      // clusters.
      int px(double v) => (v * _ratio).round();
      final fit = sdk.calcPositionForObjects(
        camera,
        object.objects,
        null,
        sdk.Padding(
          left: px(60),
          top: px(260),
          right: px(60),
          bottom: px(180),
        ),
        null,
        null,
        null,
      );
      camera.moveToCameraPosition(fit);
      return;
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
              MapControls(
                onLocate: () => unawaited(_locate()),
                onZoomIn: () => _move((z) => z + 1),
                onZoomOut: () => _move((z) => z - 1),
              ),
            ],
          ),
          null => const SizedBox.expand(),
        };
}
