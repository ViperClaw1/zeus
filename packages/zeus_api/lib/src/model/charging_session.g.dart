// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'charging_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChargingSessionCWProxy {
  ChargingSession id(String id);

  ChargingSession status(SessionStatus status);

  ChargingSession stationId(String stationId);

  ChargingSession connectorId(String connectorId);

  ChargingSession startedAt(DateTime startedAt);

  ChargingSession endedAt(DateTime? endedAt);

  ChargingSession energyWh(int? energyWh);

  ChargingSession powerW(int? powerW);

  ChargingSession socPercent(int? socPercent);

  ChargingSession cost(int? cost);

  ChargingSession holdAmount(int? holdAmount);

  ChargingSession stopReason(String? stopReason);

  ChargingSession receiptUrl(String? receiptUrl);

  ChargingSession refunded(int? refunded);

  ChargingSession failureReason(String? failureReason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChargingSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChargingSession(...).copyWith(id: 12, name: "My name")
  /// ````
  ChargingSession call({
    String id,
    SessionStatus status,
    String stationId,
    String connectorId,
    DateTime startedAt,
    DateTime? endedAt,
    int? energyWh,
    int? powerW,
    int? socPercent,
    int? cost,
    int? holdAmount,
    String? stopReason,
    String? receiptUrl,
    int? refunded,
    String? failureReason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChargingSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChargingSession.copyWith.fieldName(...)`
class _$ChargingSessionCWProxyImpl implements _$ChargingSessionCWProxy {
  const _$ChargingSessionCWProxyImpl(this._value);

  final ChargingSession _value;

  @override
  ChargingSession id(String id) => this(id: id);

  @override
  ChargingSession status(SessionStatus status) => this(status: status);

  @override
  ChargingSession stationId(String stationId) => this(stationId: stationId);

  @override
  ChargingSession connectorId(String connectorId) =>
      this(connectorId: connectorId);

  @override
  ChargingSession startedAt(DateTime startedAt) => this(startedAt: startedAt);

  @override
  ChargingSession endedAt(DateTime? endedAt) => this(endedAt: endedAt);

  @override
  ChargingSession energyWh(int? energyWh) => this(energyWh: energyWh);

  @override
  ChargingSession powerW(int? powerW) => this(powerW: powerW);

  @override
  ChargingSession socPercent(int? socPercent) => this(socPercent: socPercent);

  @override
  ChargingSession cost(int? cost) => this(cost: cost);

  @override
  ChargingSession holdAmount(int? holdAmount) => this(holdAmount: holdAmount);

  @override
  ChargingSession stopReason(String? stopReason) =>
      this(stopReason: stopReason);

  @override
  ChargingSession receiptUrl(String? receiptUrl) =>
      this(receiptUrl: receiptUrl);

  @override
  ChargingSession refunded(int? refunded) => this(refunded: refunded);

  @override
  ChargingSession failureReason(String? failureReason) =>
      this(failureReason: failureReason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChargingSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChargingSession(...).copyWith(id: 12, name: "My name")
  /// ````
  ChargingSession call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? stationId = const $CopyWithPlaceholder(),
    Object? connectorId = const $CopyWithPlaceholder(),
    Object? startedAt = const $CopyWithPlaceholder(),
    Object? endedAt = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
    Object? powerW = const $CopyWithPlaceholder(),
    Object? socPercent = const $CopyWithPlaceholder(),
    Object? cost = const $CopyWithPlaceholder(),
    Object? holdAmount = const $CopyWithPlaceholder(),
    Object? stopReason = const $CopyWithPlaceholder(),
    Object? receiptUrl = const $CopyWithPlaceholder(),
    Object? refunded = const $CopyWithPlaceholder(),
    Object? failureReason = const $CopyWithPlaceholder(),
  }) {
    return ChargingSession(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SessionStatus,
      stationId: stationId == const $CopyWithPlaceholder()
          ? _value.stationId
          // ignore: cast_nullable_to_non_nullable
          : stationId as String,
      connectorId: connectorId == const $CopyWithPlaceholder()
          ? _value.connectorId
          // ignore: cast_nullable_to_non_nullable
          : connectorId as String,
      startedAt: startedAt == const $CopyWithPlaceholder()
          ? _value.startedAt
          // ignore: cast_nullable_to_non_nullable
          : startedAt as DateTime,
      endedAt: endedAt == const $CopyWithPlaceholder()
          ? _value.endedAt
          // ignore: cast_nullable_to_non_nullable
          : endedAt as DateTime?,
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int?,
      powerW: powerW == const $CopyWithPlaceholder()
          ? _value.powerW
          // ignore: cast_nullable_to_non_nullable
          : powerW as int?,
      socPercent: socPercent == const $CopyWithPlaceholder()
          ? _value.socPercent
          // ignore: cast_nullable_to_non_nullable
          : socPercent as int?,
      cost: cost == const $CopyWithPlaceholder()
          ? _value.cost
          // ignore: cast_nullable_to_non_nullable
          : cost as int?,
      holdAmount: holdAmount == const $CopyWithPlaceholder()
          ? _value.holdAmount
          // ignore: cast_nullable_to_non_nullable
          : holdAmount as int?,
      stopReason: stopReason == const $CopyWithPlaceholder()
          ? _value.stopReason
          // ignore: cast_nullable_to_non_nullable
          : stopReason as String?,
      receiptUrl: receiptUrl == const $CopyWithPlaceholder()
          ? _value.receiptUrl
          // ignore: cast_nullable_to_non_nullable
          : receiptUrl as String?,
      refunded: refunded == const $CopyWithPlaceholder()
          ? _value.refunded
          // ignore: cast_nullable_to_non_nullable
          : refunded as int?,
      failureReason: failureReason == const $CopyWithPlaceholder()
          ? _value.failureReason
          // ignore: cast_nullable_to_non_nullable
          : failureReason as String?,
    );
  }
}

extension $ChargingSessionCopyWith on ChargingSession {
  /// Returns a callable class that can be used as follows: `instanceOfChargingSession.copyWith(...)` or like so:`instanceOfChargingSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChargingSessionCWProxy get copyWith => _$ChargingSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChargingSession _$ChargingSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChargingSession', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'status',
          'stationId',
          'connectorId',
          'startedAt',
        ],
      );
      final val = ChargingSession(
        id: $checkedConvert('id', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$SessionStatusEnumMap, v),
        ),
        stationId: $checkedConvert('stationId', (v) => v as String),
        connectorId: $checkedConvert('connectorId', (v) => v as String),
        startedAt: $checkedConvert(
          'startedAt',
          (v) => DateTime.parse(v as String),
        ),
        endedAt: $checkedConvert(
          'endedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        energyWh: $checkedConvert('energyWh', (v) => (v as num?)?.toInt()),
        powerW: $checkedConvert('powerW', (v) => (v as num?)?.toInt()),
        socPercent: $checkedConvert('socPercent', (v) => (v as num?)?.toInt()),
        cost: $checkedConvert('cost', (v) => (v as num?)?.toInt()),
        holdAmount: $checkedConvert('holdAmount', (v) => (v as num?)?.toInt()),
        stopReason: $checkedConvert('stopReason', (v) => v as String?),
        receiptUrl: $checkedConvert('receiptUrl', (v) => v as String?),
        refunded: $checkedConvert('refunded', (v) => (v as num?)?.toInt()),
        failureReason: $checkedConvert('failureReason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ChargingSessionToJson(ChargingSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$SessionStatusEnumMap[instance.status]!,
      'stationId': instance.stationId,
      'connectorId': instance.connectorId,
      'startedAt': instance.startedAt.toIso8601String(),
      'endedAt': ?instance.endedAt?.toIso8601String(),
      'energyWh': ?instance.energyWh,
      'powerW': ?instance.powerW,
      'socPercent': ?instance.socPercent,
      'cost': ?instance.cost,
      'holdAmount': ?instance.holdAmount,
      'stopReason': ?instance.stopReason,
      'receiptUrl': ?instance.receiptUrl,
      'refunded': ?instance.refunded,
      'failureReason': ?instance.failureReason,
    };

const _$SessionStatusEnumMap = {
  SessionStatus.pending: 'pending',
  SessionStatus.authorized: 'authorized',
  SessionStatus.charging: 'charging',
  SessionStatus.stopping: 'stopping',
  SessionStatus.completed: 'completed',
  SessionStatus.failed: 'failed',
};
