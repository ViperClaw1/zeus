// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminUserInputCWProxy {
  AdminUserInput phone(String phone);

  AdminUserInput role(Role role);

  AdminUserInput name(String? name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserInput(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserInput call({String phone, Role role, String? name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminUserInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminUserInput.copyWith.fieldName(...)`
class _$AdminUserInputCWProxyImpl implements _$AdminUserInputCWProxy {
  const _$AdminUserInputCWProxyImpl(this._value);

  final AdminUserInput _value;

  @override
  AdminUserInput phone(String phone) => this(phone: phone);

  @override
  AdminUserInput role(Role role) => this(role: role);

  @override
  AdminUserInput name(String? name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserInput(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserInput call({
    Object? phone = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return AdminUserInput(
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as Role,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
    );
  }
}

extension $AdminUserInputCopyWith on AdminUserInput {
  /// Returns a callable class that can be used as follows: `instanceOfAdminUserInput.copyWith(...)` or like so:`instanceOfAdminUserInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminUserInputCWProxy get copyWith => _$AdminUserInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUserInput _$AdminUserInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminUserInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone', 'role']);
      final val = AdminUserInput(
        phone: $checkedConvert('phone', (v) => v as String),
        role: $checkedConvert('role', (v) => $enumDecode(_$RoleEnumMap, v)),
        name: $checkedConvert('name', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminUserInputToJson(AdminUserInput instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'role': _$RoleEnumMap[instance.role]!,
      'name': ?instance.name,
    };

const _$RoleEnumMap = {
  Role.client: 'client',
  Role.partner: 'partner',
  Role.admin: 'admin',
  Role.accountant: 'accountant',
};
