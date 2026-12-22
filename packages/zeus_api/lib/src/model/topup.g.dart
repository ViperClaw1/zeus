// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'topup.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TopupCWProxy {
  Topup topupId(String topupId);

  Topup status(TopupStatusEnum status);

  Topup amount(int amount);

  Topup createdAt(DateTime createdAt);

  Topup redirectUrl(String? redirectUrl);

  Topup failureCode(String? failureCode);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Topup(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Topup(...).copyWith(id: 12, name: "My name")
  /// ````
  Topup call({
    String topupId,
    TopupStatusEnum status,
    int amount,
    DateTime createdAt,
    String? redirectUrl,
    String? failureCode,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTopup.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTopup.copyWith.fieldName(...)`
class _$TopupCWProxyImpl implements _$TopupCWProxy {
  const _$TopupCWProxyImpl(this._value);

  final Topup _value;

  @override
  Topup topupId(String topupId) => this(topupId: topupId);

  @override
  Topup status(TopupStatusEnum status) => this(status: status);

  @override
  Topup amount(int amount) => this(amount: amount);

  @override
  Topup createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Topup redirectUrl(String? redirectUrl) => this(redirectUrl: redirectUrl);

  @override
  Topup failureCode(String? failureCode) => this(failureCode: failureCode);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Topup(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Topup(...).copyWith(id: 12, name: "My name")
  /// ````
  Topup call({
    Object? topupId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? redirectUrl = const $CopyWithPlaceholder(),
    Object? failureCode = const $CopyWithPlaceholder(),
  }) {
    return Topup(
      topupId: topupId == const $CopyWithPlaceholder()
          ? _value.topupId
          // ignore: cast_nullable_to_non_nullable
          : topupId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as TopupStatusEnum,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      redirectUrl: redirectUrl == const $CopyWithPlaceholder()
          ? _value.redirectUrl
          // ignore: cast_nullable_to_non_nullable
          : redirectUrl as String?,
      failureCode: failureCode == const $CopyWithPlaceholder()
          ? _value.failureCode
          // ignore: cast_nullable_to_non_nullable
          : failureCode as String?,
    );
  }
}

extension $TopupCopyWith on Topup {
  /// Returns a callable class that can be used as follows: `instanceOfTopup.copyWith(...)` or like so:`instanceOfTopup.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TopupCWProxy get copyWith => _$TopupCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Topup _$TopupFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Topup', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['topupId', 'status', 'amount', 'createdAt'],
      );
      final val = Topup(
        topupId: $checkedConvert('topupId', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$TopupStatusEnumEnumMap, v),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        redirectUrl: $checkedConvert('redirectUrl', (v) => v as String?),
        failureCode: $checkedConvert('failureCode', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$TopupToJson(Topup instance) => <String, dynamic>{
  'topupId': instance.topupId,
  'status': _$TopupStatusEnumEnumMap[instance.status]!,
  'amount': instance.amount,
  'createdAt': instance.createdAt.toIso8601String(),
  'redirectUrl': ?instance.redirectUrl,
  'failureCode': ?instance.failureCode,
};

const _$TopupStatusEnumEnumMap = {
  TopupStatusEnum.pending: 'pending',
  TopupStatusEnum.succeeded: 'succeeded',
  TopupStatusEnum.failed: 'failed',
};
