// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_wallet_transactions200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ListWalletTransactions200ResponseCWProxy {
  ListWalletTransactions200Response items(List<WalletTransaction> items);

  ListWalletTransactions200Response nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListWalletTransactions200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListWalletTransactions200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListWalletTransactions200Response call({
    List<WalletTransaction> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfListWalletTransactions200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfListWalletTransactions200Response.copyWith.fieldName(...)`
class _$ListWalletTransactions200ResponseCWProxyImpl
    implements _$ListWalletTransactions200ResponseCWProxy {
  const _$ListWalletTransactions200ResponseCWProxyImpl(this._value);

  final ListWalletTransactions200Response _value;

  @override
  ListWalletTransactions200Response items(List<WalletTransaction> items) =>
      this(items: items);

  @override
  ListWalletTransactions200Response nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListWalletTransactions200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListWalletTransactions200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListWalletTransactions200Response call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return ListWalletTransactions200Response(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<WalletTransaction>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $ListWalletTransactions200ResponseCopyWith
    on ListWalletTransactions200Response {
  /// Returns a callable class that can be used as follows: `instanceOfListWalletTransactions200Response.copyWith(...)` or like so:`instanceOfListWalletTransactions200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ListWalletTransactions200ResponseCWProxy get copyWith =>
      _$ListWalletTransactions200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListWalletTransactions200Response _$ListWalletTransactions200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ListWalletTransactions200Response', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = ListWalletTransactions200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ListWalletTransactions200ResponseToJson(
  ListWalletTransactions200Response instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': ?instance.nextCursor,
};
