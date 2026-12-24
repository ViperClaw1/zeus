// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSessionCWProxy {
  AdminSession id(String id);

  AdminSession status(SessionStatus status);

  AdminSession stationId(String stationId);

  AdminSession connectorId(String connectorId);

  AdminSession startedAt(DateTime startedAt);

  AdminSession endedAt(DateTime? endedAt);

  AdminSession energyWh(int? energyWh);

  AdminSession powerW(int? powerW);

  AdminSession socPercent(int? socPercent);

  AdminSession cost(int? cost);

  AdminSession holdAmount(int? holdAmount);

  AdminSession stopReason(String? stopReason);

  AdminSession receiptUrl(String? receiptUrl);

  AdminSession refunded(int? refunded);

  AdminSession failureReason(String? failureReason);

  AdminSession client(SessionClient? client);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSession(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSession call({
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
    SessionClient? client,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminSession.copyWith.fieldName(...)`
class _$AdminSessionCWProxyImpl implements _$AdminSessionCWProxy {
  const _$AdminSessionCWProxyImpl(this._value);

  final AdminSession _value;

  @override
  AdminSession id(String id) => this(id: id);

  @override
  AdminSession status(SessionStatus status) => this(status: status);

  @override
  AdminSession stationId(String stationId) => this(stationId: stationId);

  @override
  AdminSession connectorId(String connectorId) =>
      this(connectorId: connectorId);

  @override
  AdminSession startedAt(DateTime startedAt) => this(startedAt: startedAt);

  @override
  AdminSession endedAt(DateTime? endedAt) => this(endedAt: endedAt);

  @override
  AdminSession energyWh(int? energyWh) => this(energyWh: energyWh);

  @override
  AdminSession powerW(int? powerW) => this(powerW: powerW);

  @override
  AdminSession socPercent(int? socPercent) => this(socPercent: socPercent);

  @override
  AdminSession cost(int? cost) => this(cost: cost);

  @override
  AdminSession holdAmount(int? holdAmount) => this(holdAmount: holdAmount);

  @override
  AdminSession stopReason(String? stopReason) => this(stopReason: stopReason);

  @override
  AdminSession receiptUrl(String? receiptUrl) => this(receiptUrl: receiptUrl);

  @override
  AdminSession refunded(int? refunded) => this(refunded: refunded);

  @override
  AdminSession failureReason(String? failureReason) =>
      this(failureReason: failureReason);

  @override
  AdminSession client(SessionClient? client) => this(client: client);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSession(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSession call({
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
    Object? client = const $CopyWithPlaceholder(),
  }) {
    return AdminSession(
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
      client: client == const $CopyWithPlaceholder()
          ? _value.client
          // ignore: cast_nullable_to_non_nullable
          : client as SessionClient?,
    );
  }
}

extension $AdminSessionCopyWith on AdminSession {
  /// Returns a callable class that can be used as follows: `instanceOfAdminSession.copyWith(...)` or like so:`instanceOfAdminSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSessionCWProxy get copyWith => _$AdminSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSession _$AdminSessionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminSession', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'status',
      'stationId',
      'connectorId',
      'startedAt',
      'client',
    ],
  );
  final val = AdminSession(
    id: $checkedConvert('id', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$SessionStatusEnumMap, v),
    ),
    stationId: $checkedConvert('stationId', (v) => v as String),
    connectorId: $checkedConvert('connectorId', (v) => v as String),
    startedAt: $checkedConvert('startedAt', (v) => DateTime.parse(v as String)),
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
    client: $checkedConvert(
      'client',
      (v) =>
          v == null ? null : SessionClient.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminSessionToJson(AdminSession instance) =>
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
      'client': instance.client?.toJson(),
    };

const _$SessionStatusEnumMap = {
  SessionStatus.pending: 'pending',
  SessionStatus.authorized: 'authorized',
  SessionStatus.charging: 'charging',
  SessionStatus.stopping: 'stopping',
  SessionStatus.completed: 'completed',
  SessionStatus.failed: 'failed',
};
