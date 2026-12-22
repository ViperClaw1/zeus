// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_support_tickets200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ListSupportTickets200ResponseCWProxy {
  ListSupportTickets200Response items(List<SupportTicket> items);

  ListSupportTickets200Response nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListSupportTickets200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListSupportTickets200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListSupportTickets200Response call({
    List<SupportTicket> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfListSupportTickets200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfListSupportTickets200Response.copyWith.fieldName(...)`
class _$ListSupportTickets200ResponseCWProxyImpl
    implements _$ListSupportTickets200ResponseCWProxy {
  const _$ListSupportTickets200ResponseCWProxyImpl(this._value);

  final ListSupportTickets200Response _value;

  @override
  ListSupportTickets200Response items(List<SupportTicket> items) =>
      this(items: items);

  @override
  ListSupportTickets200Response nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListSupportTickets200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListSupportTickets200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListSupportTickets200Response call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return ListSupportTickets200Response(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<SupportTicket>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $ListSupportTickets200ResponseCopyWith
    on ListSupportTickets200Response {
  /// Returns a callable class that can be used as follows: `instanceOfListSupportTickets200Response.copyWith(...)` or like so:`instanceOfListSupportTickets200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ListSupportTickets200ResponseCWProxy get copyWith =>
      _$ListSupportTickets200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListSupportTickets200Response _$ListSupportTickets200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ListSupportTickets200Response', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = ListSupportTickets200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => SupportTicket.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ListSupportTickets200ResponseToJson(
  ListSupportTickets200Response instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
