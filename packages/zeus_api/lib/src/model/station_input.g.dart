// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StationInputCWProxy {
  StationInput enabled(bool enabled);

  StationInput stationNo(int stationNo);

  StationInput name(String name);

  StationInput address(String? address);

  StationInput lat(num lat);

  StationInput lon(num lon);

  StationInput ocppId(String ocppId);

  StationInput partnerId(String? partnerId);

  StationInput partnerRateBp(int? partnerRateBp);

  StationInput tariff(Tariff tariff);

  StationInput barrierPhones(List<String>? barrierPhones);

  StationInput connectors(List<ConnectorInput> connectors);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationInput(...).copyWith(id: 12, name: "My name")
  /// ````
  StationInput call({
    bool enabled,
    int stationNo,
    String name,
    String? address,
    num lat,
    num lon,
    String ocppId,
    String? partnerId,
    int? partnerRateBp,
    Tariff tariff,
    List<String>? barrierPhones,
    List<ConnectorInput> connectors,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStationInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStationInput.copyWith.fieldName(...)`
class _$StationInputCWProxyImpl implements _$StationInputCWProxy {
  const _$StationInputCWProxyImpl(this._value);

  final StationInput _value;

  @override
  StationInput enabled(bool enabled) => this(enabled: enabled);

  @override
  StationInput stationNo(int stationNo) => this(stationNo: stationNo);

  @override
  StationInput name(String name) => this(name: name);

  @override
  StationInput address(String? address) => this(address: address);

  @override
  StationInput lat(num lat) => this(lat: lat);

  @override
  StationInput lon(num lon) => this(lon: lon);

  @override
  StationInput ocppId(String ocppId) => this(ocppId: ocppId);

  @override
  StationInput partnerId(String? partnerId) => this(partnerId: partnerId);

  @override
  StationInput partnerRateBp(int? partnerRateBp) =>
      this(partnerRateBp: partnerRateBp);

  @override
  StationInput tariff(Tariff tariff) => this(tariff: tariff);

  @override
  StationInput barrierPhones(List<String>? barrierPhones) =>
      this(barrierPhones: barrierPhones);

  @override
  StationInput connectors(List<ConnectorInput> connectors) =>
      this(connectors: connectors);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationInput(...).copyWith(id: 12, name: "My name")
  /// ````
  StationInput call({
    Object? enabled = const $CopyWithPlaceholder(),
    Object? stationNo = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? ocppId = const $CopyWithPlaceholder(),
    Object? partnerId = const $CopyWithPlaceholder(),
    Object? partnerRateBp = const $CopyWithPlaceholder(),
    Object? tariff = const $CopyWithPlaceholder(),
    Object? barrierPhones = const $CopyWithPlaceholder(),
    Object? connectors = const $CopyWithPlaceholder(),
  }) {
    return StationInput(
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      stationNo: stationNo == const $CopyWithPlaceholder()
          ? _value.stationNo
          // ignore: cast_nullable_to_non_nullable
          : stationNo as int,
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
      ocppId: ocppId == const $CopyWithPlaceholder()
          ? _value.ocppId
          // ignore: cast_nullable_to_non_nullable
          : ocppId as String,
      partnerId: partnerId == const $CopyWithPlaceholder()
          ? _value.partnerId
          // ignore: cast_nullable_to_non_nullable
          : partnerId as String?,
      partnerRateBp: partnerRateBp == const $CopyWithPlaceholder()
          ? _value.partnerRateBp
          // ignore: cast_nullable_to_non_nullable
          : partnerRateBp as int?,
      tariff: tariff == const $CopyWithPlaceholder()
          ? _value.tariff
          // ignore: cast_nullable_to_non_nullable
          : tariff as Tariff,
      barrierPhones: barrierPhones == const $CopyWithPlaceholder()
          ? _value.barrierPhones
          // ignore: cast_nullable_to_non_nullable
          : barrierPhones as List<String>?,
      connectors: connectors == const $CopyWithPlaceholder()
          ? _value.connectors
          // ignore: cast_nullable_to_non_nullable
          : connectors as List<ConnectorInput>,
    );
  }
}

extension $StationInputCopyWith on StationInput {
  /// Returns a callable class that can be used as follows: `instanceOfStationInput.copyWith(...)` or like so:`instanceOfStationInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StationInputCWProxy get copyWith => _$StationInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationInput _$StationInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StationInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'enabled',
          'stationNo',
          'name',
          'lat',
          'lon',
          'ocppId',
          'tariff',
          'connectors',
        ],
      );
      final val = StationInput(
        enabled: $checkedConvert('enabled', (v) => v as bool),
        stationNo: $checkedConvert('stationNo', (v) => (v as num).toInt()),
        name: $checkedConvert('name', (v) => v as String),
        address: $checkedConvert('address', (v) => v as String?),
        lat: $checkedConvert('lat', (v) => v as num),
        lon: $checkedConvert('lon', (v) => v as num),
        ocppId: $checkedConvert('ocppId', (v) => v as String),
        partnerId: $checkedConvert('partnerId', (v) => v as String?),
        partnerRateBp: $checkedConvert(
          'partnerRateBp',
          (v) => (v as num?)?.toInt(),
        ),
        tariff: $checkedConvert(
          'tariff',
          (v) => Tariff.fromJson(v as Map<String, dynamic>),
        ),
        barrierPhones: $checkedConvert(
          'barrierPhones',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        connectors: $checkedConvert(
          'connectors',
          (v) => (v as List<dynamic>)
              .map((e) => ConnectorInput.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StationInputToJson(StationInput instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'stationNo': instance.stationNo,
      'name': instance.name,
      'address': ?instance.address,
      'lat': instance.lat,
      'lon': instance.lon,
      'ocppId': instance.ocppId,
      'partnerId': ?instance.partnerId,
      'partnerRateBp': ?instance.partnerRateBp,
      'tariff': instance.tariff.toJson(),
      'barrierPhones': ?instance.barrierPhones,
      'connectors': instance.connectors.map((e) => e.toJson()).toList(),
    };
