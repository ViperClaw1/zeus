// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_message.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SupportMessageCWProxy {
  SupportMessage id(String id);

  SupportMessage clientId(String? clientId);

  SupportMessage author(SupportMessageAuthorEnum author);

  SupportMessage text(String? text);

  SupportMessage hasPhoto(bool hasPhoto);

  SupportMessage createdAt(DateTime createdAt);

  SupportMessage editedAt(DateTime? editedAt);

  SupportMessage deletedAt(DateTime? deletedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SupportMessage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SupportMessage(...).copyWith(id: 12, name: "My name")
  /// ````
  SupportMessage call({
    String id,
    String? clientId,
    SupportMessageAuthorEnum author,
    String? text,
    bool hasPhoto,
    DateTime createdAt,
    DateTime? editedAt,
    DateTime? deletedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSupportMessage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSupportMessage.copyWith.fieldName(...)`
class _$SupportMessageCWProxyImpl implements _$SupportMessageCWProxy {
  const _$SupportMessageCWProxyImpl(this._value);

  final SupportMessage _value;

  @override
  SupportMessage id(String id) => this(id: id);

  @override
  SupportMessage clientId(String? clientId) => this(clientId: clientId);

  @override
  SupportMessage author(SupportMessageAuthorEnum author) =>
      this(author: author);

  @override
  SupportMessage text(String? text) => this(text: text);

  @override
  SupportMessage hasPhoto(bool hasPhoto) => this(hasPhoto: hasPhoto);

  @override
  SupportMessage createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  SupportMessage editedAt(DateTime? editedAt) => this(editedAt: editedAt);

  @override
  SupportMessage deletedAt(DateTime? deletedAt) => this(deletedAt: deletedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SupportMessage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SupportMessage(...).copyWith(id: 12, name: "My name")
  /// ````
  SupportMessage call({
    Object? id = const $CopyWithPlaceholder(),
    Object? clientId = const $CopyWithPlaceholder(),
    Object? author = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
    Object? hasPhoto = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? editedAt = const $CopyWithPlaceholder(),
    Object? deletedAt = const $CopyWithPlaceholder(),
  }) {
    return SupportMessage(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      clientId: clientId == const $CopyWithPlaceholder()
          ? _value.clientId
          // ignore: cast_nullable_to_non_nullable
          : clientId as String?,
      author: author == const $CopyWithPlaceholder()
          ? _value.author
          // ignore: cast_nullable_to_non_nullable
          : author as SupportMessageAuthorEnum,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String?,
      hasPhoto: hasPhoto == const $CopyWithPlaceholder()
          ? _value.hasPhoto
          // ignore: cast_nullable_to_non_nullable
          : hasPhoto as bool,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      editedAt: editedAt == const $CopyWithPlaceholder()
          ? _value.editedAt
          // ignore: cast_nullable_to_non_nullable
          : editedAt as DateTime?,
      deletedAt: deletedAt == const $CopyWithPlaceholder()
          ? _value.deletedAt
          // ignore: cast_nullable_to_non_nullable
          : deletedAt as DateTime?,
    );
  }
}

extension $SupportMessageCopyWith on SupportMessage {
  /// Returns a callable class that can be used as follows: `instanceOfSupportMessage.copyWith(...)` or like so:`instanceOfSupportMessage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SupportMessageCWProxy get copyWith => _$SupportMessageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportMessage _$SupportMessageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SupportMessage', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'author', 'hasPhoto', 'createdAt'],
      );
      final val = SupportMessage(
        id: $checkedConvert('id', (v) => v as String),
        clientId: $checkedConvert('clientId', (v) => v as String?),
        author: $checkedConvert(
          'author',
          (v) => $enumDecode(_$SupportMessageAuthorEnumEnumMap, v),
        ),
        text: $checkedConvert('text', (v) => v as String?),
        hasPhoto: $checkedConvert('hasPhoto', (v) => v as bool),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        editedAt: $checkedConvert(
          'editedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        deletedAt: $checkedConvert(
          'deletedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SupportMessageToJson(SupportMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clientId': ?instance.clientId,
      'author': _$SupportMessageAuthorEnumEnumMap[instance.author]!,
      'text': ?instance.text,
      'hasPhoto': instance.hasPhoto,
      'createdAt': instance.createdAt.toIso8601String(),
      'editedAt': ?instance.editedAt?.toIso8601String(),
      'deletedAt': ?instance.deletedAt?.toIso8601String(),
    };

const _$SupportMessageAuthorEnumEnumMap = {
  SupportMessageAuthorEnum.user: 'user',
  SupportMessageAuthorEnum.operator_: 'operator',
  SupportMessageAuthorEnum.system: 'system',
};
