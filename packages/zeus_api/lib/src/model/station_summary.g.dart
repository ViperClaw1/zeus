// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StationSummaryCWProxy {
  StationSummary id(String id);

  StationSummary number(String number);

  StationSummary name(String name);

  StationSummary address(String? address);

  StationSummary lat(num lat);

  StationSummary lon(num lon);

  StationSummary online(bool online);

  StationSummary enabled(bool enabled);

  StationSummary maxPowerKw(num maxPowerKw);

  StationSummary availableConnectors(int availableConnectors);

  StationSummary totalConnectors(int totalConnectors);

  StationSummary connectors(List<Connector> connectors);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  StationSummary call({
    String id,
    String number,
    String name,
    String? address,
    num lat,
    num lon,
    bool online,
    bool enabled,
    num maxPowerKw,
    int availableConnectors,
    int totalConnectors,
    List<Connector> connectors,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStationSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStationSummary.copyWith.fieldName(...)`
class _$StationSummaryCWProxyImpl implements _$StationSummaryCWProxy {
  const _$StationSummaryCWProxyImpl(this._value);

  final StationSummary _value;

  @override
  StationSummary id(String id) => this(id: id);

  @override
  StationSummary number(String number) => this(number: number);

  @override
  StationSummary name(String name) => this(name: name);

  @override
  StationSummary address(String? address) => this(address: address);

  @override
  StationSummary lat(num lat) => this(lat: lat);

  @override
  StationSummary lon(num lon) => this(lon: lon);

  @override
  StationSummary online(bool online) => this(online: online);

  @override
  StationSummary enabled(bool enabled) => this(enabled: enabled);

  @override
  StationSummary maxPowerKw(num maxPowerKw) => this(maxPowerKw: maxPowerKw);

  @override
  StationSummary availableConnectors(int availableConnectors) =>
      this(availableConnectors: availableConnectors);

  @override
  StationSummary totalConnectors(int totalConnectors) =>
      this(totalConnectors: totalConnectors);

  @override
  StationSummary connectors(List<Connector> connectors) =>
      this(connectors: connectors);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  StationSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? online = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
    Object? maxPowerKw = const $CopyWithPlaceholder(),
    Object? availableConnectors = const $CopyWithPlaceholder(),
    Object? totalConnectors = const $CopyWithPlaceholder(),
    Object? connectors = const $CopyWithPlaceholder(),
  }) {
    return StationSummary(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      number: number == const $CopyWithPlaceholder()
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      address: address == const $CopyWithPlaceholder()
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as String?,
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num,
      online: online == const $CopyWithPlaceholder()
          ? _value.online
          // ignore: cast_nullable_to_non_nullable
          : online as bool,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      maxPowerKw: maxPowerKw == const $CopyWithPlaceholder()
          ? _value.maxPowerKw
          // ignore: cast_nullable_to_non_nullable
          : maxPowerKw as num,
      availableConnectors: availableConnectors == const $CopyWithPlaceholder()
          ? _value.availableConnectors
          // ignore: cast_nullable_to_non_nullable
          : availableConnectors as int,
      totalConnectors: totalConnectors == const $CopyWithPlaceholder()
          ? _value.totalConnectors
          // ignore: cast_nullable_to_non_nullable
          : totalConnectors as int,
      connectors: connectors == const $CopyWithPlaceholder()
          ? _value.connectors
          // ignore: cast_nullable_to_non_nullable
          : connectors as List<Connector>,
    );
  }
}

extension $StationSummaryCopyWith on StationSummary {
  /// Returns a callable class that can be used as follows: `instanceOfStationSummary.copyWith(...)` or like so:`instanceOfStationSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StationSummaryCWProxy get copyWith => _$StationSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationSummary _$StationSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StationSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'number',
          'name',
          'lat',
          'lon',
          'online',
          'enabled',
          'maxPowerKw',
          'availableConnectors',
          'totalConnectors',
          'connectors',
        ],
      );
      final val = StationSummary(
        id: $checkedConvert('id', (v) => v as String),
        number: $checkedConvert('number', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        address: $checkedConvert('address', (v) => v as String?),
        lat: $checkedConvert('lat', (v) => v as num),
        lon: $checkedConvert('lon', (v) => v as num),
        online: $checkedConvert('online', (v) => v as bool),
        enabled: $checkedConvert('enabled', (v) => v as bool),
        maxPowerKw: $checkedConvert('maxPowerKw', (v) => v as num),
        availableConnectors: $checkedConvert(
          'availableConnectors',
          (v) => (v as num).toInt(),
        ),
        totalConnectors: $checkedConvert(
          'totalConnectors',
          (v) => (v as num).toInt(),
        ),
        connectors: $checkedConvert(
          'connectors',
          (v) => (v as List<dynamic>)
              .map((e) => Connector.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StationSummaryToJson(StationSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'name': instance.name,
      'address': ?instance.address,
      'lat': instance.lat,
      'lon': instance.lon,
      'online': instance.online,
      'enabled': instance.enabled,
      'maxPowerKw': instance.maxPowerKw,
      'availableConnectors': instance.availableConnectors,
      'totalConnectors': instance.totalConnectors,
      'connectors': instance.connectors.map((e) => e.toJson()).toList(),
    };
