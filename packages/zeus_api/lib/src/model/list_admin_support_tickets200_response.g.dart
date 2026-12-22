// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_admin_support_tickets200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ListAdminSupportTickets200ResponseCWProxy {
  ListAdminSupportTickets200Response items(List<AdminSupportTicket> items);

  ListAdminSupportTickets200Response nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListAdminSupportTickets200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListAdminSupportTickets200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListAdminSupportTickets200Response call({
    List<AdminSupportTicket> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfListAdminSupportTickets200Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfListAdminSupportTickets200Response.copyWith.fieldName(...)`
class _$ListAdminSupportTickets200ResponseCWProxyImpl
    implements _$ListAdminSupportTickets200ResponseCWProxy {
  const _$ListAdminSupportTickets200ResponseCWProxyImpl(this._value);

  final ListAdminSupportTickets200Response _value;

  @override
  ListAdminSupportTickets200Response items(List<AdminSupportTicket> items) =>
      this(items: items);

  @override
  ListAdminSupportTickets200Response nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ListAdminSupportTickets200Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ListAdminSupportTickets200Response(...).copyWith(id: 12, name: "My name")
  /// ````
  ListAdminSupportTickets200Response call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return ListAdminSupportTickets200Response(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminSupportTicket>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $ListAdminSupportTickets200ResponseCopyWith
    on ListAdminSupportTickets200Response {
  /// Returns a callable class that can be used as follows: `instanceOfListAdminSupportTickets200Response.copyWith(...)` or like so:`instanceOfListAdminSupportTickets200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ListAdminSupportTickets200ResponseCWProxy get copyWith =>
      _$ListAdminSupportTickets200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListAdminSupportTickets200Response _$ListAdminSupportTickets200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ListAdminSupportTickets200Response', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = ListAdminSupportTickets200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => AdminSupportTicket.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ListAdminSupportTickets200ResponseToJson(
  ListAdminSupportTickets200Response instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
