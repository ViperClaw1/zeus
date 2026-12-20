import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';

/// Stations for sections that only know their ids (a charge of a user).
final stationsByIdProvider = Provider<Map<String, AdminStation>>(
  (ref) => {
    for (final s
        in ref.watch(stationsProvider).valueOrNull ?? const <AdminStation>[])
      s.id: s,
  },
);
