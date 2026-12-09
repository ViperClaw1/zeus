// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connector_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ConnectorInputCWProxy {
  ConnectorInput ocppConnectorId(int ocppConnectorId);

  ConnectorInput type(ConnectorType type);

  ConnectorInput currentType(ConnectorInputCurrentTypeEnum currentType);

  ConnectorInput powerKw(num powerKw);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ConnectorInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ConnectorInput(...).copyWith(id: 12, name: "My name")
  /// ````
  ConnectorInput call({
    int ocppConnectorId,
    ConnectorType type,
    ConnectorInputCurrentTypeEnum currentType,
    num powerKw,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfConnectorInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfConnectorInput.copyWith.fieldName(...)`
class _$ConnectorInputCWProxyImpl implements _$ConnectorInputCWProxy {
  const _$ConnectorInputCWProxyImpl(this._value);

  final ConnectorInput _value;

  @override
  ConnectorInput ocppConnectorId(int ocppConnectorId) =>
      this(ocppConnectorId: ocppConnectorId);

  @override
  ConnectorInput type(ConnectorType type) => this(type: type);

  @override
  ConnectorInput currentType(ConnectorInputCurrentTypeEnum currentType) =>
      this(currentType: currentType);

  @override
  ConnectorInput powerKw(num powerKw) => this(powerKw: powerKw);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ConnectorInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ConnectorInput(...).copyWith(id: 12, name: "My name")
  /// ````
  ConnectorInput call({
    Object? ocppConnectorId = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? currentType = const $CopyWithPlaceholder(),
    Object? powerKw = const $CopyWithPlaceholder(),
  }) {
    return ConnectorInput(
      ocppConnectorId: ocppConnectorId == const $CopyWithPlaceholder()
          ? _value.ocppConnectorId
          // ignore: cast_nullable_to_non_nullable
          : ocppConnectorId as int,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ConnectorType,
      currentType: currentType == const $CopyWithPlaceholder()
          ? _value.currentType
          // ignore: cast_nullable_to_non_nullable
          : currentType as ConnectorInputCurrentTypeEnum,
      powerKw: powerKw == const $CopyWithPlaceholder()
          ? _value.powerKw
          // ignore: cast_nullable_to_non_nullable
          : powerKw as num,
    );
  }
}

extension $ConnectorInputCopyWith on ConnectorInput {
  /// Returns a callable class that can be used as follows: `instanceOfConnectorInput.copyWith(...)` or like so:`instanceOfConnectorInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ConnectorInputCWProxy get copyWith => _$ConnectorInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectorInput _$ConnectorInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ConnectorInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'ocppConnectorId',
          'type',
          'currentType',
          'powerKw',
        ],
      );
      final val = ConnectorInput(
        ocppConnectorId: $checkedConvert(
          'ocppConnectorId',
          (v) => (v as num).toInt(),
        ),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$ConnectorTypeEnumMap, v),
        ),
        currentType: $checkedConvert(
          'currentType',
          (v) => $enumDecode(_$ConnectorInputCurrentTypeEnumEnumMap, v),
        ),
        powerKw: $checkedConvert('powerKw', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$ConnectorInputToJson(
  ConnectorInput instance,
) => <String, dynamic>{
  'ocppConnectorId': instance.ocppConnectorId,
  'type': _$ConnectorTypeEnumMap[instance.type]!,
  'currentType': _$ConnectorInputCurrentTypeEnumEnumMap[instance.currentType]!,
  'powerKw': instance.powerKw,
};

const _$ConnectorTypeEnumMap = {
  ConnectorType.CCS2: 'CCS2',
  ConnectorType.TYPE2: 'TYPE2',
  ConnectorType.GBT: 'GBT',
  ConnectorType.CHADEMO: 'CHADEMO',
};

const _$ConnectorInputCurrentTypeEnumEnumMap = {
  ConnectorInputCurrentTypeEnum.AC: 'AC',
  ConnectorInputCurrentTypeEnum.DC: 'DC',
};
