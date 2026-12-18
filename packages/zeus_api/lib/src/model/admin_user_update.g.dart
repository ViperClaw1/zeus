// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminUserUpdateCWProxy {
  AdminUserUpdate name(String? name);

  AdminUserUpdate blocked(bool blocked);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserUpdate call({String? name, bool blocked});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminUserUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminUserUpdate.copyWith.fieldName(...)`
class _$AdminUserUpdateCWProxyImpl implements _$AdminUserUpdateCWProxy {
  const _$AdminUserUpdateCWProxyImpl(this._value);

  final AdminUserUpdate _value;

  @override
  AdminUserUpdate name(String? name) => this(name: name);

  @override
  AdminUserUpdate blocked(bool blocked) => this(blocked: blocked);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserUpdate call({
    Object? name = const $CopyWithPlaceholder(),
    Object? blocked = const $CopyWithPlaceholder(),
  }) {
    return AdminUserUpdate(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      blocked: blocked == const $CopyWithPlaceholder()
          ? _value.blocked
          // ignore: cast_nullable_to_non_nullable
          : blocked as bool,
    );
  }
}

extension $AdminUserUpdateCopyWith on AdminUserUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfAdminUserUpdate.copyWith(...)` or like so:`instanceOfAdminUserUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminUserUpdateCWProxy get copyWith => _$AdminUserUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUserUpdate _$AdminUserUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminUserUpdate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'blocked']);
      final val = AdminUserUpdate(
        name: $checkedConvert('name', (v) => v as String?),
        blocked: $checkedConvert('blocked', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$AdminUserUpdateToJson(AdminUserUpdate instance) =>
    <String, dynamic>{'name': instance.name, 'blocked': instance.blocked};
