// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_actor.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditActorCWProxy {
  AuditActor phone(String phone);

  AuditActor name(String? name);

  AuditActor role(Role role);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditActor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditActor(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditActor call({String phone, String? name, Role role});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditActor.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditActor.copyWith.fieldName(...)`
class _$AuditActorCWProxyImpl implements _$AuditActorCWProxy {
  const _$AuditActorCWProxyImpl(this._value);

  final AuditActor _value;

  @override
  AuditActor phone(String phone) => this(phone: phone);

  @override
  AuditActor name(String? name) => this(name: name);

  @override
  AuditActor role(Role role) => this(role: role);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditActor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditActor(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditActor call({
    Object? phone = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
  }) {
    return AuditActor(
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

extension $AuditActorCopyWith on AuditActor {
  /// Returns a callable class that can be used as follows: `instanceOfAuditActor.copyWith(...)` or like so:`instanceOfAuditActor.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditActorCWProxy get copyWith => _$AuditActorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditActor _$AuditActorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditActor', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone', 'name', 'role']);
      final val = AuditActor(
        phone: $checkedConvert('phone', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String?),
        role: $checkedConvert('role', (v) => $enumDecode(_$RoleEnumMap, v)),
      );
      return val;
    });

Map<String, dynamic> _$AuditActorToJson(AuditActor instance) =>
    <String, dynamic>{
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
