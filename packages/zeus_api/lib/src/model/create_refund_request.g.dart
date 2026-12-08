// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_refund_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateRefundRequestCWProxy {
  CreateRefundRequest sessionId(String sessionId);

  CreateRefundRequest amount(int amount);

  CreateRefundRequest reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRefundRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRefundRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRefundRequest call({String sessionId, int amount, String reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateRefundRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateRefundRequest.copyWith.fieldName(...)`
class _$CreateRefundRequestCWProxyImpl implements _$CreateRefundRequestCWProxy {
  const _$CreateRefundRequestCWProxyImpl(this._value);

  final CreateRefundRequest _value;

  @override
  CreateRefundRequest sessionId(String sessionId) => this(sessionId: sessionId);

  @override
  CreateRefundRequest amount(int amount) => this(amount: amount);

  @override
  CreateRefundRequest reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRefundRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRefundRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRefundRequest call({
    Object? sessionId = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return CreateRefundRequest(
      sessionId: sessionId == const $CopyWithPlaceholder()
          ? _value.sessionId
          // ignore: cast_nullable_to_non_nullable
          : sessionId as String,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $CreateRefundRequestCopyWith on CreateRefundRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateRefundRequest.copyWith(...)` or like so:`instanceOfCreateRefundRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateRefundRequestCWProxy get copyWith =>
      _$CreateRefundRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateRefundRequest _$CreateRefundRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateRefundRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['sessionId', 'amount', 'reason']);
      final val = CreateRefundRequest(
        sessionId: $checkedConvert('sessionId', (v) => v as String),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CreateRefundRequestToJson(
  CreateRefundRequest instance,
) => <String, dynamic>{
  'sessionId': instance.sessionId,
  'amount': instance.amount,
  'reason': instance.reason,
};
