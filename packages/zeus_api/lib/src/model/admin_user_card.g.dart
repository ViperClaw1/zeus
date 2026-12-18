// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_card.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminUserCardCWProxy {
  AdminUserCard id(String id);

  AdminUserCard phone(String phone);

  AdminUserCard name(String? name);

  AdminUserCard role(Role role);

  AdminUserCard balance(int balance);

  AdminUserCard sessions(int sessions);

  AdminUserCard createdAt(DateTime createdAt);

  AdminUserCard blocked(bool blocked);

  AdminUserCard charging(bool charging);

  AdminUserCard energyWh(int energyWh);

  AdminUserCard spent(int spent);

  AdminUserCard activeSession(ChargingSession? activeSession);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserCard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserCard(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserCard call({
    String id,
    String phone,
    String? name,
    Role role,
    int balance,
    int sessions,
    DateTime createdAt,
    bool blocked,
    bool charging,
    int energyWh,
    int spent,
    ChargingSession? activeSession,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminUserCard.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminUserCard.copyWith.fieldName(...)`
class _$AdminUserCardCWProxyImpl implements _$AdminUserCardCWProxy {
  const _$AdminUserCardCWProxyImpl(this._value);

  final AdminUserCard _value;

  @override
  AdminUserCard id(String id) => this(id: id);

  @override
  AdminUserCard phone(String phone) => this(phone: phone);

  @override
  AdminUserCard name(String? name) => this(name: name);

  @override
  AdminUserCard role(Role role) => this(role: role);

  @override
  AdminUserCard balance(int balance) => this(balance: balance);

  @override
  AdminUserCard sessions(int sessions) => this(sessions: sessions);

  @override
  AdminUserCard createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  AdminUserCard blocked(bool blocked) => this(blocked: blocked);

  @override
  AdminUserCard charging(bool charging) => this(charging: charging);

  @override
  AdminUserCard energyWh(int energyWh) => this(energyWh: energyWh);

  @override
  AdminUserCard spent(int spent) => this(spent: spent);

  @override
  AdminUserCard activeSession(ChargingSession? activeSession) =>
      this(activeSession: activeSession);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserCard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserCard(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserCard call({
    Object? id = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? balance = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? blocked = const $CopyWithPlaceholder(),
    Object? charging = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
    Object? spent = const $CopyWithPlaceholder(),
    Object? activeSession = const $CopyWithPlaceholder(),
  }) {
    return AdminUserCard(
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
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int,
      spent: spent == const $CopyWithPlaceholder()
          ? _value.spent
          // ignore: cast_nullable_to_non_nullable
          : spent as int,
      activeSession: activeSession == const $CopyWithPlaceholder()
          ? _value.activeSession
          // ignore: cast_nullable_to_non_nullable
          : activeSession as ChargingSession?,
    );
  }
}

extension $AdminUserCardCopyWith on AdminUserCard {
  /// Returns a callable class that can be used as follows: `instanceOfAdminUserCard.copyWith(...)` or like so:`instanceOfAdminUserCard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminUserCardCWProxy get copyWith => _$AdminUserCardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUserCard _$AdminUserCardFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminUserCard', json, ($checkedConvert) {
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
          'energyWh',
          'spent',
          'activeSession',
        ],
      );
      final val = AdminUserCard(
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
        energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
        spent: $checkedConvert('spent', (v) => (v as num).toInt()),
        activeSession: $checkedConvert(
          'activeSession',
          (v) => v == null
              ? null
              : ChargingSession.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminUserCardToJson(AdminUserCard instance) =>
    <String, dynamic>{
      'id': instance.id,
      'phone': instance.phone,
      'name': instance.name,
      'role': _$RoleEnumMap[instance.role]!,
      'balance': instance.balance,
      'sessions': instance.sessions,
      'createdAt': instance.createdAt.toIso8601String(),
      'blocked': instance.blocked,
      'charging': instance.charging,
      'energyWh': instance.energyWh,
      'spent': instance.spent,
      'activeSession': instance.activeSession?.toJson(),
    };

const _$RoleEnumMap = {
  Role.client: 'client',
  Role.partner: 'partner',
  Role.admin: 'admin',
  Role.accountant: 'accountant',
};
