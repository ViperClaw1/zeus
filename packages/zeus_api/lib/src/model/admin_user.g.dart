// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminUserCWProxy {
  AdminUser id(String id);

  AdminUser phone(String phone);

  AdminUser name(String? name);

  AdminUser role(Role role);

  AdminUser balance(int balance);

  AdminUser sessions(int sessions);

  AdminUser createdAt(DateTime createdAt);

  AdminUser blocked(bool blocked);

  AdminUser charging(bool charging);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUser(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUser(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUser call({
    String id,
    String phone,
    String? name,
    Role role,
    int balance,
    int sessions,
    DateTime createdAt,
    bool blocked,
    bool charging,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminUser.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminUser.copyWith.fieldName(...)`
class _$AdminUserCWProxyImpl implements _$AdminUserCWProxy {
  const _$AdminUserCWProxyImpl(this._value);

  final AdminUser _value;

  @override
  AdminUser id(String id) => this(id: id);

  @override
  AdminUser phone(String phone) => this(phone: phone);

  @override
  AdminUser name(String? name) => this(name: name);

  @override
  AdminUser role(Role role) => this(role: role);

  @override
  AdminUser balance(int balance) => this(balance: balance);

  @override
  AdminUser sessions(int sessions) => this(sessions: sessions);

  @override
  AdminUser createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  AdminUser blocked(bool blocked) => this(blocked: blocked);

  @override
  AdminUser charging(bool charging) => this(charging: charging);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUser(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUser(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUser call({
    Object? id = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? balance = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? blocked = const $CopyWithPlaceholder(),
    Object? charging = const $CopyWithPlaceholder(),
  }) {
    return AdminUser(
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
      balance: balance == const $CopyWithPlaceholder()
          ? _value.balance
          // ignore: cast_nullable_to_non_nullable
          : balance as int,
      sessions: sessions == const $CopyWithPlaceholder()
          ? _value.sessions
          // ignore: cast_nullable_to_non_nullable
          : sessions as int,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      blocked: blocked == const $CopyWithPlaceholder()
          ? _value.blocked
          // ignore: cast_nullable_to_non_nullable
          : blocked as bool,
      charging: charging == const $CopyWithPlaceholder()
          ? _value.charging
          // ignore: cast_nullable_to_non_nullable
          : charging as bool,
    );
  }
}

extension $AdminUserCopyWith on AdminUser {
  /// Returns a callable class that can be used as follows: `instanceOfAdminUser.copyWith(...)` or like so:`instanceOfAdminUser.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminUserCWProxy get copyWith => _$AdminUserCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUser _$AdminUserFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminUser', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'phone',
          'name',
          'role',
          'balance',
          'sessions',
          'createdAt',
          'blocked',
          'charging',
        ],
      );
      final val = AdminUser(
        id: $checkedConvert('id', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String?),
        role: $checkedConvert('role', (v) => $enumDecode(_$RoleEnumMap, v)),
        balance: $checkedConvert('balance', (v) => (v as num).toInt()),
        sessions: $checkedConvert('sessions', (v) => (v as num).toInt()),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        blocked: $checkedConvert('blocked', (v) => v as bool),
        charging: $checkedConvert('charging', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$AdminUserToJson(AdminUser instance) => <String, dynamic>{
  'id': instance.id,
  'phone': instance.phone,
  'name': instance.name,
  'role': _$RoleEnumMap[instance.role]!,
  'balance': instance.balance,
  'sessions': instance.sessions,
  'createdAt': instance.createdAt.toIso8601String(),
  'blocked': instance.blocked,
  'charging': instance.charging,
};

const _$RoleEnumMap = {
  Role.client: 'client',
  Role.partner: 'partner',
  Role.admin: 'admin',
  Role.accountant: 'accountant',
};
