// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_support_message_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EditSupportMessageRequestCWProxy {
  EditSupportMessageRequest text(String text);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EditSupportMessageRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EditSupportMessageRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  EditSupportMessageRequest call({String text});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEditSupportMessageRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEditSupportMessageRequest.copyWith.fieldName(...)`
class _$EditSupportMessageRequestCWProxyImpl
    implements _$EditSupportMessageRequestCWProxy {
  const _$EditSupportMessageRequestCWProxyImpl(this._value);

  final EditSupportMessageRequest _value;

  @override
  EditSupportMessageRequest text(String text) => this(text: text);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EditSupportMessageRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EditSupportMessageRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  EditSupportMessageRequest call({
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return EditSupportMessageRequest(
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $EditSupportMessageRequestCopyWith on EditSupportMessageRequest {
  /// Returns a callable class that can be used as follows: `instanceOfEditSupportMessageRequest.copyWith(...)` or like so:`instanceOfEditSupportMessageRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EditSupportMessageRequestCWProxy get copyWith =>
      _$EditSupportMessageRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditSupportMessageRequest _$EditSupportMessageRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EditSupportMessageRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['text']);
  final val = EditSupportMessageRequest(
    text: $checkedConvert('text', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$EditSupportMessageRequestToJson(
  EditSupportMessageRequest instance,
) => <String, dynamic>{'text': instance.text};
