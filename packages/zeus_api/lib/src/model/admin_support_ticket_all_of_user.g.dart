// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_support_ticket_all_of_user.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSupportTicketAllOfUserCWProxy {
  AdminSupportTicketAllOfUser id(String id);

  AdminSupportTicketAllOfUser phone(String phone);

  AdminSupportTicketAllOfUser name(String? name);

  AdminSupportTicketAllOfUser role(Role role);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSupportTicketAllOfUser(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSupportTicketAllOfUser(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSupportTicketAllOfUser call({
    String id,
    String phone,
    String? name,
    Role role,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminSupportTicketAllOfUser.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminSupportTicketAllOfUser.copyWith.fieldName(...)`
class _$AdminSupportTicketAllOfUserCWProxyImpl
    implements _$AdminSupportTicketAllOfUserCWProxy {
  const _$AdminSupportTicketAllOfUserCWProxyImpl(this._value);

  final AdminSupportTicketAllOfUser _value;

  @override
  AdminSupportTicketAllOfUser id(String id) => this(id: id);

  @override
  AdminSupportTicketAllOfUser phone(String phone) => this(phone: phone);

  @override
  AdminSupportTicketAllOfUser name(String? name) => this(name: name);

  @override
  AdminSupportTicketAllOfUser role(Role role) => this(role: role);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSupportTicketAllOfUser(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSupportTicketAllOfUser(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSupportTicketAllOfUser call({
    Object? id = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
  }) {
    return AdminSupportTicketAllOfUser(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as Role,
    );
  }
}

extension $AdminSupportTicketAllOfUserCopyWith on AdminSupportTicketAllOfUser {
  /// Returns a callable class that can be used as follows: `instanceOfAdminSupportTicketAllOfUser.copyWith(...)` or like so:`instanceOfAdminSupportTicketAllOfUser.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSupportTicketAllOfUserCWProxy get copyWith =>
      _$AdminSupportTicketAllOfUserCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSupportTicketAllOfUser _$AdminSupportTicketAllOfUserFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminSupportTicketAllOfUser', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'phone', 'name', 'role']);
  final val = AdminSupportTicketAllOfUser(
    id: $checkedConvert('id', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String?),
    role: $checkedConvert('role', (v) => $enumDecode(_$RoleEnumMap, v)),
  );
  return val;
});

Map<String, dynamic> _$AdminSupportTicketAllOfUserToJson(
  AdminSupportTicketAllOfUser instance,
) => <String, dynamic>{
  'id': instance.id,
  'phone': instance.phone,
  'name': instance.name,
  'role': _$RoleEnumMap[instance.role]!,
};

const _$RoleEnumMap = {
  Role.client: 'client',
  Role.partner: 'partner',
  Role.admin: 'admin',
  Role.accountant: 'accountant',
};
