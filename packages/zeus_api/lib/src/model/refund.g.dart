// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RefundCWProxy {
  Refund id(String id);

  Refund sessionId(String sessionId);

  Refund amount(int amount);

  Refund refunded(int refunded);

  Refund createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Refund(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Refund(...).copyWith(id: 12, name: "My name")
  /// ````
  Refund call({
    String id,
    String sessionId,
    int amount,
    int refunded,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRefund.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRefund.copyWith.fieldName(...)`
class _$RefundCWProxyImpl implements _$RefundCWProxy {
  const _$RefundCWProxyImpl(this._value);

  final Refund _value;

  @override
  Refund id(String id) => this(id: id);

  @override
  Refund sessionId(String sessionId) => this(sessionId: sessionId);

  @override
  Refund amount(int amount) => this(amount: amount);

  @override
  Refund refunded(int refunded) => this(refunded: refunded);

  @override
  Refund createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Refund(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Refund(...).copyWith(id: 12, name: "My name")
  /// ````
  Refund call({
    Object? id = const $CopyWithPlaceholder(),
    Object? sessionId = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? refunded = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Refund(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      sessionId: sessionId == const $CopyWithPlaceholder()
          ? _value.sessionId
          // ignore: cast_nullable_to_non_nullable
          : sessionId as String,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      refunded: refunded == const $CopyWithPlaceholder()
          ? _value.refunded
          // ignore: cast_nullable_to_non_nullable
          : refunded as int,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $RefundCopyWith on Refund {
  /// Returns a callable class that can be used as follows: `instanceOfRefund.copyWith(...)` or like so:`instanceOfRefund.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RefundCWProxy get copyWith => _$RefundCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Refund _$RefundFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Refund', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'sessionId', 'amount', 'refunded', 'createdAt'],
  );
  final val = Refund(
    id: $checkedConvert('id', (v) => v as String),
    sessionId: $checkedConvert('sessionId', (v) => v as String),
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    refunded: $checkedConvert('refunded', (v) => (v as num).toInt()),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$RefundToJson(Refund instance) => <String, dynamic>{
  'id': instance.id,
  'sessionId': instance.sessionId,
  'amount': instance.amount,
  'refunded': instance.refunded,
  'createdAt': instance.createdAt.toIso8601String(),
};
