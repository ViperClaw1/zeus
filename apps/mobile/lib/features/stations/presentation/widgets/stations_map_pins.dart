part of 'stations_map.dart';

/// Station and cluster markers: pins rendered to PNG (see pin_images.dart),
/// cached by look + status + label.
extension _Pins on _StationsMapState {
  Future<_Pin> _pin(String key, Widget pin, PinLook? look) =>
      _pins.putIfAbsent(key, () async {
        final p = await renderPin(pin, view: _view, pixelRatio: _ratio);
        return (
          image: sdk.ImageLoader(_sdk).loadPngFromByteData(
            p.png,
            p.height,
            p.width,
          ),
          width: p.logicalWidth,
          anchorY: look == null ? 0.5 : pinAnchorY(look, p, _ratio),
        );
      });

  Future<void> _showStations() async {
    final manager = _manager;
    if (manager == null) return;
    final generation = ++_generation;
    final l10n = AppLocalizations.of(context);
    final look = _look;
    final stations = widget.stations;
    // The cluster renderer is synchronous: every possible count is ready.
    for (var n = 2; n <= min(stations.length, 100); n++) {
      _clusters[n] ??= (await _pin('c$n', clusterPin(n, l10n), null)).image;
    }
    final markers = <sdk.Marker>[];
    for (final s in stations) {
      final status = pinStatus(s).name;
      final p = await _pin(
        look == PinLook.detailed
            ? '${look.name}:$status:${pinLabel(s, l10n)}'
            : '${look.name}:$status',
        stationPin(s, look, l10n),
        look,
      );
      markers.add(
        sdk.Marker(
          sdk.MarkerOptions(
            position: sdk.GeoPointWithElevation(
              latitude: sdk.Latitude(s.lat),
              longitude: sdk.Longitude(s.lon),
            ),
            icon: p.image,
            anchor: sdk.Anchor(y: p.anchorY),
            iconWidth: sdk.LogicalPixel(p.width),
            userData: s.id,
          ),
        ),
      );
    }
    if (generation != _generation || !mounted) return;
    manager
      ..removeAll()
      ..addObjects(markers);
  }
}

typedef _Pin = ({sdk.Image image, double width, double anchorY});

class _ClusterRenderer implements sdk.SimpleClusterRenderer {
  _ClusterRenderer(this._icons);

  /// Filled by `_showStations` before markers are added.
  final Map<int, sdk.Image> _icons;

  @override
  sdk.SimpleClusterOptions renderCluster(sdk.SimpleClusterObject cluster) =>
      sdk.SimpleClusterOptions(
        icon: _icons[min(cluster.objectCount, 100)],
        iconWidth: const sdk.LogicalPixel(48 + 2 * pinGlow),
        zIndex: const sdk.ZIndex(1),
      );
}
