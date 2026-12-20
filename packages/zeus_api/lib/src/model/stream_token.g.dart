// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stream_token.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StreamTokenCWProxy {
  StreamToken token(String token);

  StreamToken expiresAt(DateTime expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StreamToken(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StreamToken(...).copyWith(id: 12, name: "My name")
  /// ````
  StreamToken call({String token, DateTime expiresAt});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStreamToken.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStreamToken.copyWith.fieldName(...)`
class _$StreamTokenCWProxyImpl implements _$StreamTokenCWProxy {
  const _$StreamTokenCWProxyImpl(this._value);

  final StreamToken _value;

  @override
  StreamToken token(String token) => this(token: token);

  @override
  StreamToken expiresAt(DateTime expiresAt) => this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StreamToken(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StreamToken(...).copyWith(id: 12, name: "My name")
  /// ````
  StreamToken call({
    Object? token = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return StreamToken(
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime,
    );
  }
}

extension $StreamTokenCopyWith on StreamToken {
  /// Returns a callable class that can be used as follows: `instanceOfStreamToken.copyWith(...)` or like so:`instanceOfStreamToken.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StreamTokenCWProxy get copyWith => _$StreamTokenCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StreamToken _$StreamTokenFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StreamToken', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['token', 'expiresAt']);
      final val = StreamToken(
        token: $checkedConvert('token', (v) => v as String),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StreamTokenToJson(StreamToken instance) =>
    <String, dynamic>{
      'token': instance.token,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };
