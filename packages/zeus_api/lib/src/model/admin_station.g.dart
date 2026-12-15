// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_station.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminStationCWProxy {
  AdminStation id(String id);

  AdminStation number(String number);

  AdminStation name(String name);

  AdminStation address(String? address);

  AdminStation lat(num lat);

  AdminStation lon(num lon);

  AdminStation online(bool online);

  AdminStation enabled(bool enabled);

  AdminStation maxPowerKw(num maxPowerKw);

  AdminStation availableConnectors(int availableConnectors);

  AdminStation totalConnectors(int totalConnectors);

  AdminStation connectors(List<Connector> connectors);

  AdminStation photos(List<String>? photos);

  AdminStation tariff(Tariff tariff);

  AdminStation barrierPhones(List<String>? barrierPhones);

  AdminStation stationNo(int stationNo);

  AdminStation ocppId(String ocppId);

  AdminStation partnerId(String? partnerId);

  AdminStation partnerName(String? partnerName);

  AdminStation partnerRateBp(int? partnerRateBp);

  AdminStation activeSessions(
    List<AdminStationAllOfActiveSessions> activeSessions,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminStation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminStation(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminStation call({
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
    int stationNo,
    String ocppId,
    String? partnerId,
    String? partnerName,
    int? partnerRateBp,
    List<AdminStationAllOfActiveSessions> activeSessions,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminStation.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminStation.copyWith.fieldName(...)`
class _$AdminStationCWProxyImpl implements _$AdminStationCWProxy {
  const _$AdminStationCWProxyImpl(this._value);

  final AdminStation _value;

  @override
  AdminStation id(String id) => this(id: id);

  @override
  AdminStation number(String number) => this(number: number);

  @override
  AdminStation name(String name) => this(name: name);

  @override
  AdminStation address(String? address) => this(address: address);

  @override
  AdminStation lat(num lat) => this(lat: lat);

  @override
  AdminStation lon(num lon) => this(lon: lon);

  @override
  AdminStation online(bool online) => this(online: online);

  @override
  AdminStation enabled(bool enabled) => this(enabled: enabled);

  @override
  AdminStation maxPowerKw(num maxPowerKw) => this(maxPowerKw: maxPowerKw);

  @override
  AdminStation availableConnectors(int availableConnectors) =>
      this(availableConnectors: availableConnectors);

  @override
  AdminStation totalConnectors(int totalConnectors) =>
      this(totalConnectors: totalConnectors);

  @override
  AdminStation connectors(List<Connector> connectors) =>
      this(connectors: connectors);

  @override
  AdminStation photos(List<String>? photos) => this(photos: photos);

  @override
  AdminStation tariff(Tariff tariff) => this(tariff: tariff);

  @override
  AdminStation barrierPhones(List<String>? barrierPhones) =>
      this(barrierPhones: barrierPhones);

  @override
  AdminStation stationNo(int stationNo) => this(stationNo: stationNo);

  @override
  AdminStation ocppId(String ocppId) => this(ocppId: ocppId);

  @override
  AdminStation partnerId(String? partnerId) => this(partnerId: partnerId);

  @override
  AdminStation partnerName(String? partnerName) =>
      this(partnerName: partnerName);

  @override
  AdminStation partnerRateBp(int? partnerRateBp) =>
      this(partnerRateBp: partnerRateBp);

  @override
  AdminStation activeSessions(
    List<AdminStationAllOfActiveSessions> activeSessions,
  ) => this(activeSessions: activeSessions);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminStation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminStation(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminStation call({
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
    Object? stationNo = const $CopyWithPlaceholder(),
    Object? ocppId = const $CopyWithPlaceholder(),
    Object? partnerId = const $CopyWithPlaceholder(),
    Object? partnerName = const $CopyWithPlaceholder(),
    Object? partnerRateBp = const $CopyWithPlaceholder(),
    Object? activeSessions = const $CopyWithPlaceholder(),
  }) {
    return AdminStation(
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
      stationNo: stationNo == const $CopyWithPlaceholder()
          ? _value.stationNo
          // ignore: cast_nullable_to_non_nullable
          : stationNo as int,
      ocppId: ocppId == const $CopyWithPlaceholder()
          ? _value.ocppId
          // ignore: cast_nullable_to_non_nullable
          : ocppId as String,
      partnerId: partnerId == const $CopyWithPlaceholder()
          ? _value.partnerId
          // ignore: cast_nullable_to_non_nullable
          : partnerId as String?,
      partnerName: partnerName == const $CopyWithPlaceholder()
          ? _value.partnerName
          // ignore: cast_nullable_to_non_nullable
          : partnerName as String?,
      partnerRateBp: partnerRateBp == const $CopyWithPlaceholder()
          ? _value.partnerRateBp
          // ignore: cast_nullable_to_non_nullable
          : partnerRateBp as int?,
      activeSessions: activeSessions == const $CopyWithPlaceholder()
          ? _value.activeSessions
          // ignore: cast_nullable_to_non_nullable
          : activeSessions as List<AdminStationAllOfActiveSessions>,
    );
  }
}

extension $AdminStationCopyWith on AdminStation {
  /// Returns a callable class that can be used as follows: `instanceOfAdminStation.copyWith(...)` or like so:`instanceOfAdminStation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminStationCWProxy get copyWith => _$AdminStationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminStation _$AdminStationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminStation', json, ($checkedConvert) {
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
          'stationNo',
          'ocppId',
          'partnerId',
          'partnerName',
          'partnerRateBp',
          'activeSessions',
        ],
      );
      final val = AdminStation(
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
        stationNo: $checkedConvert('stationNo', (v) => (v as num).toInt()),
        ocppId: $checkedConvert('ocppId', (v) => v as String),
        partnerId: $checkedConvert('partnerId', (v) => v as String?),
        partnerName: $checkedConvert('partnerName', (v) => v as String?),
        partnerRateBp: $checkedConvert(
          'partnerRateBp',
          (v) => (v as num?)?.toInt(),
        ),
        activeSessions: $checkedConvert(
          'activeSessions',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AdminStationAllOfActiveSessions.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminStationToJson(AdminStation instance) =>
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
      'photos': ?instance.photos,
      'tariff': instance.tariff.toJson(),
      'barrierPhones': instance.barrierPhones,
      'stationNo': instance.stationNo,
      'ocppId': instance.ocppId,
      'partnerId': instance.partnerId,
      'partnerName': instance.partnerName,
      'partnerRateBp': instance.partnerRateBp,
      'activeSessions': instance.activeSessions.map((e) => e.toJson()).toList(),
    };
