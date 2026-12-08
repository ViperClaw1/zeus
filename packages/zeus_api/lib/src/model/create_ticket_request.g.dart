// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_ticket_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateTicketRequestCWProxy {
  CreateTicketRequest text(String text);

  CreateTicketRequest sessionId(String? sessionId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTicketRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTicketRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTicketRequest call({String text, String? sessionId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateTicketRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateTicketRequest.copyWith.fieldName(...)`
class _$CreateTicketRequestCWProxyImpl implements _$CreateTicketRequestCWProxy {
  const _$CreateTicketRequestCWProxyImpl(this._value);

  final CreateTicketRequest _value;

  @override
  CreateTicketRequest text(String text) => this(text: text);

  @override
  CreateTicketRequest sessionId(String? sessionId) =>
      this(sessionId: sessionId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateTicketRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateTicketRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateTicketRequest call({
    Object? text = const $CopyWithPlaceholder(),
    Object? sessionId = const $CopyWithPlaceholder(),
  }) {
    return CreateTicketRequest(
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
      sessionId: sessionId == const $CopyWithPlaceholder()
          ? _value.sessionId
          // ignore: cast_nullable_to_non_nullable
          : sessionId as String?,
    );
  }
}

extension $CreateTicketRequestCopyWith on CreateTicketRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateTicketRequest.copyWith(...)` or like so:`instanceOfCreateTicketRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateTicketRequestCWProxy get copyWith =>
      _$CreateTicketRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTicketRequest _$CreateTicketRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateTicketRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['text']);
      final val = CreateTicketRequest(
        text: $checkedConvert('text', (v) => v as String),
        sessionId: $checkedConvert('sessionId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreateTicketRequestToJson(
  CreateTicketRequest instance,
) => <String, dynamic>{'text': instance.text, 'sessionId': ?instance.sessionId};
