// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_transaction.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalletTransactionCWProxy {
  WalletTransaction id(String id);

  WalletTransaction type(WalletTransactionTypeEnum type);

  WalletTransaction amount(int amount);

  WalletTransaction createdAt(DateTime createdAt);

  WalletTransaction sessionId(String? sessionId);

  WalletTransaction method(WalletTransactionMethodEnum? method);

  WalletTransaction receiptUrl(String? receiptUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletTransaction(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletTransaction(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletTransaction call({
    String id,
    WalletTransactionTypeEnum type,
    int amount,
    DateTime createdAt,
    String? sessionId,
    WalletTransactionMethodEnum? method,
    String? receiptUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfWalletTransaction.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfWalletTransaction.copyWith.fieldName(...)`
class _$WalletTransactionCWProxyImpl implements _$WalletTransactionCWProxy {
  const _$WalletTransactionCWProxyImpl(this._value);

  final WalletTransaction _value;

  @override
  WalletTransaction id(String id) => this(id: id);

  @override
  WalletTransaction type(WalletTransactionTypeEnum type) => this(type: type);

  @override
  WalletTransaction amount(int amount) => this(amount: amount);

  @override
  WalletTransaction createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  WalletTransaction sessionId(String? sessionId) => this(sessionId: sessionId);

  @override
  WalletTransaction method(WalletTransactionMethodEnum? method) =>
      this(method: method);

  @override
  WalletTransaction receiptUrl(String? receiptUrl) =>
      this(receiptUrl: receiptUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WalletTransaction(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WalletTransaction(...).copyWith(id: 12, name: "My name")
  /// ````
  WalletTransaction call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? sessionId = const $CopyWithPlaceholder(),
    Object? method = const $CopyWithPlaceholder(),
    Object? receiptUrl = const $CopyWithPlaceholder(),
  }) {
    return WalletTransaction(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as WalletTransactionTypeEnum,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      sessionId: sessionId == const $CopyWithPlaceholder()
          ? _value.sessionId
          // ignore: cast_nullable_to_non_nullable
          : sessionId as String?,
      method: method == const $CopyWithPlaceholder()
          ? _value.method
          // ignore: cast_nullable_to_non_nullable
          : method as WalletTransactionMethodEnum?,
      receiptUrl: receiptUrl == const $CopyWithPlaceholder()
          ? _value.receiptUrl
          // ignore: cast_nullable_to_non_nullable
          : receiptUrl as String?,
    );
  }
}

extension $WalletTransactionCopyWith on WalletTransaction {
  /// Returns a callable class that can be used as follows: `instanceOfWalletTransaction.copyWith(...)` or like so:`instanceOfWalletTransaction.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalletTransactionCWProxy get copyWith =>
      _$WalletTransactionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletTransaction _$WalletTransactionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WalletTransaction', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'type',
          'amount',
          'createdAt',
          'sessionId',
          'method',
          'receiptUrl',
        ],
      );
      final val = WalletTransaction(
        id: $checkedConvert('id', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$WalletTransactionTypeEnumEnumMap, v),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        sessionId: $checkedConvert('sessionId', (v) => v as String?),
        method: $checkedConvert(
          'method',
          (v) => $enumDecodeNullable(_$WalletTransactionMethodEnumEnumMap, v),
        ),
        receiptUrl: $checkedConvert('receiptUrl', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$WalletTransactionToJson(WalletTransaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$WalletTransactionTypeEnumEnumMap[instance.type]!,
      'amount': instance.amount,
      'createdAt': instance.createdAt.toIso8601String(),
      'sessionId': instance.sessionId,
      'method': _$WalletTransactionMethodEnumEnumMap[instance.method],
      'receiptUrl': instance.receiptUrl,
    };

const _$WalletTransactionTypeEnumEnumMap = {
  WalletTransactionTypeEnum.topup: 'topup',
  WalletTransactionTypeEnum.charging: 'charging',
  WalletTransactionTypeEnum.refund: 'refund',
  WalletTransactionTypeEnum.adjustment: 'adjustment',
};

const _$WalletTransactionMethodEnumEnumMap = {
  WalletTransactionMethodEnum.kaspi: 'kaspi',
  WalletTransactionMethodEnum.card: 'card',
};
