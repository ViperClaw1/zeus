import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';

final locationRepositoryProvider = Provider<LocationRepository>(
  (_) => LocationRepository(),
);

/// Wraps geolocator: permission, location service, one fix.
class LocationRepository {
  /// The user's position, or null: no permission, location off or no fix in
  /// 10 s. The map works without it. [openSettings]: on an explicit tap,
  /// send the user to the settings that block it.
  Future<LatLon?> current({bool openSettings = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (openSettings) await Geolocator.openLocationSettings();
        return null;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        if (openSettings) await Geolocator.openAppSettings();
        return null;
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return null;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return (lat: p.latitude, lon: p.longitude);
    } on Exception {
      // Timeout or platform error: same as no location.
      return null;
    }
  }
}

/// Asked once when the home opens; [MyLocation.locate] asks again on tap.
final myLocationProvider = AsyncNotifierProvider<MyLocation, LatLon?>(
  MyLocation.new,
);

class MyLocation extends AsyncNotifier<LatLon?> {
  @override
  Future<LatLon?> build() => ref.read(locationRepositoryProvider).current();

  Future<LatLon?> locate() async {
    final me = await ref
        .read(locationRepositoryProvider)
        .current(openSettings: true);
    state = AsyncData(me);
    return me;
  }
}
