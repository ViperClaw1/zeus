// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_support_messages200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ListSupportMessages200ResponseCWProxy {
  ListSupportMessages200Response items(List<SupportMessage> items);

  ListSupportMessages200Response nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListSupportMessages200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListSupportMessages200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListSupportMessages200Response call({
    List<SupportMessage> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfListSupportMessages200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfListSupportMessages200Response.copyWith.fieldName(...)`
class _$ListSupportMessages200ResponseCWProxyImpl
    implements _$ListSupportMessages200ResponseCWProxy {
  const _$ListSupportMessages200ResponseCWProxyImpl(this._value);

  final ListSupportMessages200Response _value;

  @override
  ListSupportMessages200Response items(List<SupportMessage> items) =>
      this(items: items);

  @override
  ListSupportMessages200Response nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListSupportMessages200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListSupportMessages200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListSupportMessages200Response call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return ListSupportMessages200Response(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<SupportMessage>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $ListSupportMessages200ResponseCopyWith
    on ListSupportMessages200Response {
  /// Returns a callable class that can be used as follows: `instanceOfListSupportMessages200Response.copyWith(...)` or like so:`instanceOfListSupportMessages200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ListSupportMessages200ResponseCWProxy get copyWith =>
      _$ListSupportMessages200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListSupportMessages200Response _$ListSupportMessages200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ListSupportMessages200Response', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = ListSupportMessages200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => SupportMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ListSupportMessages200ResponseToJson(
  ListSupportMessages200Response instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
