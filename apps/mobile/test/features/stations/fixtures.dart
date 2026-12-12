import 'package:zeus_mobile/features/stations/domain/station.dart';

StationConnector connector({
  String id = 'c1',
  ConnectorType type = ConnectorType.ccs2,
  int powerKw = 60,
  bool isDc = true,
  ConnectorStatus status = ConnectorStatus.available,
}) => StationConnector(
  id: id,
  ocppConnectorId: 1,
  type: type,
  powerKw: powerKw,
  isDc: isDc,
  status: status,
);

/// «Манаса»: by default one free DC CCS2 60 kW and one busy AC Type 2.
Station station({
  String id = 's1',
  bool online = true,
  List<StationConnector>? connectors,
}) {
  final list =
      connectors ??
      [
        connector(),
        connector(
          id: 'c2',
          type: ConnectorType.type2,
          powerKw: 22,
          isDc: false,
          status: ConnectorStatus.occupied,
        ),
      ];
  return Station(
    id: id,
    number: 'ZEUS #24',
    name: 'Манаса',
    address: 'пр. Манаса, 101',
    lat: 43.23,
    lon: 76.9,
    online: online,
    maxPowerKw: list.fold(0, (m, c) => c.powerKw > m ? c.powerKw : m),
    availableConnectors: online ? list.where((c) => c.isAvailable).length : 0,
    totalConnectors: list.length,
    connectors: list,
  );
}
