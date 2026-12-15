// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StationCWProxy {
  Station id(String id);

  Station number(String number);

  Station name(String name);

  Station address(String? address);

  Station lat(num lat);

  Station lon(num lon);

  Station online(bool online);

  Station enabled(bool enabled);

  Station maxPowerKw(num maxPowerKw);

  Station availableConnectors(int availableConnectors);

  Station totalConnectors(int totalConnectors);

  Station connectors(List<Connector> connectors);

  Station photos(List<String>? photos);

  Station tariff(Tariff tariff);

  Station barrierPhones(List<String>? barrierPhones);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Station(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Station(...).copyWith(id: 12, name: "My name")
  /// ````
  Station call({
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
    List<String>? photos,
    Tariff tariff,
    List<String>? barrierPhones,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStation.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStation.copyWith.fieldName(...)`
class _$StationCWProxyImpl implements _$StationCWProxy {
  const _$StationCWProxyImpl(this._value);

  final Station _value;

  @override
  Station id(String id) => this(id: id);

  @override
  Station number(String number) => this(number: number);

  @override
  Station name(String name) => this(name: name);

  @override
  Station address(String? address) => this(address: address);

  @override
  Station lat(num lat) => this(lat: lat);

  @override
  Station lon(num lon) => this(lon: lon);

  @override
  Station online(bool online) => this(online: online);

  @override
  Station enabled(bool enabled) => this(enabled: enabled);

  @override
  Station maxPowerKw(num maxPowerKw) => this(maxPowerKw: maxPowerKw);

  @override
  Station availableConnectors(int availableConnectors) =>
      this(availableConnectors: availableConnectors);

  @override
  Station totalConnectors(int totalConnectors) =>
      this(totalConnectors: totalConnectors);

  @override
  Station connectors(List<Connector> connectors) =>
      this(connectors: connectors);

  @override
  Station photos(List<String>? photos) => this(photos: photos);

  @override
  Station tariff(Tariff tariff) => this(tariff: tariff);

  @override
  Station barrierPhones(List<String>? barrierPhones) =>
      this(barrierPhones: barrierPhones);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Station(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Station(...).copyWith(id: 12, name: "My name")
  /// ````
  Station call({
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
    Object? photos = const $CopyWithPlaceholder(),
    Object? tariff = const $CopyWithPlaceholder(),
    Object? barrierPhones = const $CopyWithPlaceholder(),
  }) {
    return Station(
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
      photos: photos == const $CopyWithPlaceholder()
          ? _value.photos
          // ignore: cast_nullable_to_non_nullable
          : photos as List<String>?,
      tariff: tariff == const $CopyWithPlaceholder()
          ? _value.tariff
          // ignore: cast_nullable_to_non_nullable
          : tariff as Tariff,
      barrierPhones: barrierPhones == const $CopyWithPlaceholder()
          ? _value.barrierPhones
          // ignore: cast_nullable_to_non_nullable
          : barrierPhones as List<String>?,
    );
  }
}

extension $StationCopyWith on Station {
  /// Returns a callable class that can be used as follows: `instanceOfStation.copyWith(...)` or like so:`instanceOfStation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StationCWProxy get copyWith => _$StationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Station _$StationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Station', json, ($checkedConvert) {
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
          'tariff',
          'barrierPhones',
        ],
      );
      final val = Station(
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
        photos: $checkedConvert(
          'photos',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        tariff: $checkedConvert(
          'tariff',
          (v) => Tariff.fromJson(v as Map<String, dynamic>),
        ),
        barrierPhones: $checkedConvert(
          'barrierPhones',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StationToJson(Station instance) => <String, dynamic>{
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
  'photos': ?instance.photos,
  'tariff': instance.tariff.toJson(),
  'barrierPhones': instance.barrierPhones,
};
