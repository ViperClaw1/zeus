// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_session_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StartSessionRequestCWProxy {
  StartSessionRequest connectorId(String connectorId);

  StartSessionRequest limit(StartSessionRequestLimit? limit);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequest call({
    String connectorId,
    StartSessionRequestLimit? limit,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStartSessionRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStartSessionRequest.copyWith.fieldName(...)`
class _$StartSessionRequestCWProxyImpl implements _$StartSessionRequestCWProxy {
  const _$StartSessionRequestCWProxyImpl(this._value);

  final StartSessionRequest _value;

  @override
  StartSessionRequest connectorId(String connectorId) =>
      this(connectorId: connectorId);

  @override
  StartSessionRequest limit(StartSessionRequestLimit? limit) =>
      this(limit: limit);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StartSessionRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StartSessionRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  StartSessionRequest call({
    Object? connectorId = const $CopyWithPlaceholder(),
    Object? limit = const $CopyWithPlaceholder(),
  }) {
    return StartSessionRequest(
      connectorId: connectorId == const $CopyWithPlaceholder()
          ? _value.connectorId
          // ignore: cast_nullable_to_non_nullable
          : connectorId as String,
      limit: limit == const $CopyWithPlaceholder()
          ? _value.limit
          // ignore: cast_nullable_to_non_nullable
          : limit as StartSessionRequestLimit?,
    );
  }
}

extension $StartSessionRequestCopyWith on StartSessionRequest {
  /// Returns a callable class that can be used as follows: `instanceOfStartSessionRequest.copyWith(...)` or like so:`instanceOfStartSessionRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StartSessionRequestCWProxy get copyWith =>
      _$StartSessionRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartSessionRequest _$StartSessionRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StartSessionRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['connectorId']);
      final val = StartSessionRequest(
        connectorId: $checkedConvert('connectorId', (v) => v as String),
        limit: $checkedConvert(
          'limit',
          (v) => v == null
              ? null
              : StartSessionRequestLimit.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StartSessionRequestToJson(
  StartSessionRequest instance,
) => <String, dynamic>{
  'connectorId': instance.connectorId,
  'limit': ?instance.limit?.toJson(),
};
