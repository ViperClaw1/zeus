// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connector.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ConnectorCWProxy {
  Connector id(String id);

  Connector ocppConnectorId(int? ocppConnectorId);

  Connector type(ConnectorType type);

  Connector powerKw(num powerKw);

  Connector currentType(ConnectorCurrentTypeEnum? currentType);

  Connector status(ConnectorStatus status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Connector(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Connector(...).copyWith(id: 12, name: "My name")
  /// ````
  Connector call({
    String id,
    int? ocppConnectorId,
    ConnectorType type,
    num powerKw,
    ConnectorCurrentTypeEnum? currentType,
    ConnectorStatus status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfConnector.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfConnector.copyWith.fieldName(...)`
class _$ConnectorCWProxyImpl implements _$ConnectorCWProxy {
  const _$ConnectorCWProxyImpl(this._value);

  final Connector _value;

  @override
  Connector id(String id) => this(id: id);

  @override
  Connector ocppConnectorId(int? ocppConnectorId) =>
      this(ocppConnectorId: ocppConnectorId);

  @override
  Connector type(ConnectorType type) => this(type: type);

  @override
  Connector powerKw(num powerKw) => this(powerKw: powerKw);

  @override
  Connector currentType(ConnectorCurrentTypeEnum? currentType) =>
      this(currentType: currentType);

  @override
  Connector status(ConnectorStatus status) => this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Connector(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Connector(...).copyWith(id: 12, name: "My name")
  /// ````
  Connector call({
    Object? id = const $CopyWithPlaceholder(),
    Object? ocppConnectorId = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? powerKw = const $CopyWithPlaceholder(),
    Object? currentType = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return Connector(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      ocppConnectorId: ocppConnectorId == const $CopyWithPlaceholder()
          ? _value.ocppConnectorId
          // ignore: cast_nullable_to_non_nullable
          : ocppConnectorId as int?,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ConnectorType,
      powerKw: powerKw == const $CopyWithPlaceholder()
          ? _value.powerKw
          // ignore: cast_nullable_to_non_nullable
          : powerKw as num,
      currentType: currentType == const $CopyWithPlaceholder()
          ? _value.currentType
          // ignore: cast_nullable_to_non_nullable
          : currentType as ConnectorCurrentTypeEnum?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ConnectorStatus,
    );
  }
}

extension $ConnectorCopyWith on Connector {
  /// Returns a callable class that can be used as follows: `instanceOfConnector.copyWith(...)` or like so:`instanceOfConnector.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ConnectorCWProxy get copyWith => _$ConnectorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Connector _$ConnectorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Connector', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'type', 'powerKw', 'status']);
      final val = Connector(
        id: $checkedConvert('id', (v) => v as String),
        ocppConnectorId: $checkedConvert(
          'ocppConnectorId',
          (v) => (v as num?)?.toInt(),
        ),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ConnectorTypeEnumMap, v),
        ),
        powerKw: $checkedConvert('powerKw', (v) => v as num),
        currentType: $checkedConvert(
          'currentType',
          (v) => $enumDecodeNullable(_$ConnectorCurrentTypeEnumEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$ConnectorStatusEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ConnectorToJson(Connector instance) => <String, dynamic>{
  'id': instance.id,
  'ocppConnectorId': ?instance.ocppConnectorId,
  'type': _$ConnectorTypeEnumMap[instance.type]!,
  'powerKw': instance.powerKw,
  'currentType': ?_$ConnectorCurrentTypeEnumEnumMap[instance.currentType],
  'status': _$ConnectorStatusEnumMap[instance.status]!,
};

const _$ConnectorTypeEnumMap = {
  ConnectorType.CCS2: 'CCS2',
  ConnectorType.TYPE2: 'TYPE2',
  ConnectorType.GBT: 'GBT',
  ConnectorType.CHADEMO: 'CHADEMO',
};

const _$ConnectorCurrentTypeEnumEnumMap = {
  ConnectorCurrentTypeEnum.AC: 'AC',
  ConnectorCurrentTypeEnum.DC: 'DC',
};

const _$ConnectorStatusEnumMap = {
  ConnectorStatus.available: 'available',
  ConnectorStatus.occupied: 'occupied',
  ConnectorStatus.charging: 'charging',
  ConnectorStatus.faulted: 'faulted',
  ConnectorStatus.unavailable: 'unavailable',
  ConnectorStatus.offline: 'offline',
};
