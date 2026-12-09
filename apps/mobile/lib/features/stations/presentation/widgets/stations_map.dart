import 'dart:async';

import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import 'package:flutter/material.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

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

  final sdk.Context _sdk = sdk.DGis.initialize(
    keySource: sdk.KeySource.fromAsset(
      const sdk.KeyFromAsset('assets/dgissdk.key'),
    ),
  );
  late final _controller = sdk.MapWidgetController(
    _sdk,
    controllerOptions: const sdk.MapControllerOptions(position: _almaty),
  );
  sdk.MapObjectManager? _manager;
  Map<StationMarker, sdk.Image> _icons = const {};

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    final map = await _controller.mapAsync;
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
    _controller.addObjectTappedCallback(_onTap);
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

  void _onTap(sdk.RenderedObjectInfo info) {
    final object = info.item.item;
    if (object is sdk.SimpleClusterObject) {
      final camera = _controller.map?.camera;
      final p = object.position;
      camera?.moveToCameraPosition(
        sdk.CameraPosition(
          point: sdk.GeoPoint(latitude: p.latitude, longitude: p.longitude),
          zoom: sdk.Zoom(camera.position.zoom.value + 2),
        ),
      );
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
  Widget build(BuildContext context) =>
      sdk.MapWidget(sdkContext: _sdk, controller: _controller);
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
