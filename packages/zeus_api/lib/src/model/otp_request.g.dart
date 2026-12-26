// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OtpRequestCWProxy {
  OtpRequest phone(String phone);

  OtpRequest language(OtpRequestLanguageEnum? language);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OtpRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OtpRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  OtpRequest call({String phone, OtpRequestLanguageEnum? language});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOtpRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOtpRequest.copyWith.fieldName(...)`
class _$OtpRequestCWProxyImpl implements _$OtpRequestCWProxy {
  const _$OtpRequestCWProxyImpl(this._value);

  final OtpRequest _value;

  @override
  OtpRequest phone(String phone) => this(phone: phone);

  @override
  OtpRequest language(OtpRequestLanguageEnum? language) =>
      this(language: language);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OtpRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OtpRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  OtpRequest call({
    Object? phone = const $CopyWithPlaceholder(),
    Object? language = const $CopyWithPlaceholder(),
  }) {
    return OtpRequest(
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      language: language == const $CopyWithPlaceholder()
          ? _value.language
          // ignore: cast_nullable_to_non_nullable
          : language as OtpRequestLanguageEnum?,
    );
  }
}

extension $OtpRequestCopyWith on OtpRequest {
  /// Returns a callable class that can be used as follows: `instanceOfOtpRequest.copyWith(...)` or like so:`instanceOfOtpRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OtpRequestCWProxy get copyWith => _$OtpRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpRequest _$OtpRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OtpRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone']);
      final val = OtpRequest(
        phone: $checkedConvert('phone', (v) => v as String),
        language: $checkedConvert(
          'language',
          (v) => $enumDecodeNullable(_$OtpRequestLanguageEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OtpRequestToJson(OtpRequest instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'language': ?_$OtpRequestLanguageEnumEnumMap[instance.language],
    };

const _$OtpRequestLanguageEnumEnumMap = {
  OtpRequestLanguageEnum.ru: 'ru',
  OtpRequestLanguageEnum.kk: 'kk',
};
