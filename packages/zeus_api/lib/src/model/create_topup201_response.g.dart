// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_topup201_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateTopup201ResponseCWProxy {
  CreateTopup201Response topupId(String topupId);

  CreateTopup201Response status(CreateTopup201ResponseStatusEnum status);

  CreateTopup201Response redirectUrl(String? redirectUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTopup201Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTopup201Response(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTopup201Response call({
    String topupId,
    CreateTopup201ResponseStatusEnum status,
    String? redirectUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateTopup201Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateTopup201Response.copyWith.fieldName(...)`
class _$CreateTopup201ResponseCWProxyImpl
    implements _$CreateTopup201ResponseCWProxy {
  const _$CreateTopup201ResponseCWProxyImpl(this._value);

  final CreateTopup201Response _value;

  @override
  CreateTopup201Response topupId(String topupId) => this(topupId: topupId);

  @override
  CreateTopup201Response status(CreateTopup201ResponseStatusEnum status) =>
      this(status: status);

  @override
  CreateTopup201Response redirectUrl(String? redirectUrl) =>
      this(redirectUrl: redirectUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTopup201Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTopup201Response(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTopup201Response call({
    Object? topupId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? redirectUrl = const $CopyWithPlaceholder(),
  }) {
    return CreateTopup201Response(
      topupId: topupId == const $CopyWithPlaceholder()
          ? _value.topupId
          // ignore: cast_nullable_to_non_nullable
          : topupId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CreateTopup201ResponseStatusEnum,
      redirectUrl: redirectUrl == const $CopyWithPlaceholder()
          ? _value.redirectUrl
          // ignore: cast_nullable_to_non_nullable
          : redirectUrl as String?,
    );
  }
}

extension $CreateTopup201ResponseCopyWith on CreateTopup201Response {
  /// Returns a callable class that can be used as follows: `instanceOfCreateTopup201Response.copyWith(...)` or like so:`instanceOfCreateTopup201Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateTopup201ResponseCWProxy get copyWith =>
      _$CreateTopup201ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTopup201Response _$CreateTopup201ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateTopup201Response', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['topupId', 'status']);
  final val = CreateTopup201Response(
    topupId: $checkedConvert('topupId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CreateTopup201ResponseStatusEnumEnumMap, v),
    ),
    redirectUrl: $checkedConvert('redirectUrl', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CreateTopup201ResponseToJson(
  CreateTopup201Response instance,
) => <String, dynamic>{
  'topupId': instance.topupId,
  'status': _$CreateTopup201ResponseStatusEnumEnumMap[instance.status]!,
  'redirectUrl': ?instance.redirectUrl,
};

const _$CreateTopup201ResponseStatusEnumEnumMap = {
  CreateTopup201ResponseStatusEnum.pending: 'pending',
  CreateTopup201ResponseStatusEnum.succeeded: 'succeeded',
  CreateTopup201ResponseStatusEnum.failed: 'failed',
};
