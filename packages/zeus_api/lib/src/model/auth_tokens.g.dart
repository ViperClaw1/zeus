// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_tokens.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuthTokensCWProxy {
  AuthTokens accessToken(String accessToken);

  AuthTokens refreshToken(String? refreshToken);

  AuthTokens role(Role role);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthTokens(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthTokens(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthTokens call({String accessToken, String? refreshToken, Role role});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuthTokens.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuthTokens.copyWith.fieldName(...)`
class _$AuthTokensCWProxyImpl implements _$AuthTokensCWProxy {
  const _$AuthTokensCWProxyImpl(this._value);

  final AuthTokens _value;

  @override
  AuthTokens accessToken(String accessToken) => this(accessToken: accessToken);

  @override
  AuthTokens refreshToken(String? refreshToken) =>
      this(refreshToken: refreshToken);

  @override
  AuthTokens role(Role role) => this(role: role);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthTokens(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthTokens(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthTokens call({
    Object? accessToken = const $CopyWithPlaceholder(),
    Object? refreshToken = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
  }) {
    return AuthTokens(
      accessToken: accessToken == const $CopyWithPlaceholder()
          ? _value.accessToken
          // ignore: cast_nullable_to_non_nullable
          : accessToken as String,
      refreshToken: refreshToken == const $CopyWithPlaceholder()
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as Role,
    );
  }
}

extension $AuthTokensCopyWith on AuthTokens {
  /// Returns a callable class that can be used as follows: `instanceOfAuthTokens.copyWith(...)` or like so:`instanceOfAuthTokens.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuthTokensCWProxy get copyWith => _$AuthTokensCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthTokens _$AuthTokensFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuthTokens', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['accessToken', 'refreshToken', 'role'],
      );
      final val = AuthTokens(
        accessToken: $checkedConvert('accessToken', (v) => v as String),
        refreshToken: $checkedConvert('refreshToken', (v) => v as String?),
        role: $checkedConvert('role', (v) => $enumDecode(_$RoleEnumMap, v)),
      );
      return val;
    });

Map<String, dynamic> _$AuthTokensToJson(AuthTokens instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'role': _$RoleEnumMap[instance.role]!,
    };

const _$RoleEnumMap = {
  Role.client: 'client',
  Role.partner: 'partner',
  Role.admin: 'admin',
  Role.accountant: 'accountant',
};
