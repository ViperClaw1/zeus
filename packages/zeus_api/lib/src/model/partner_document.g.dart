// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_document.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PartnerDocumentCWProxy {
  PartnerDocument id(String id);

  PartnerDocument title(String title);

  PartnerDocument sizeBytes(int sizeBytes);

  PartnerDocument createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerDocument(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerDocument(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerDocument call({
    String id,
    String title,
    int sizeBytes,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPartnerDocument.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPartnerDocument.copyWith.fieldName(...)`
class _$PartnerDocumentCWProxyImpl implements _$PartnerDocumentCWProxy {
  const _$PartnerDocumentCWProxyImpl(this._value);

  final PartnerDocument _value;

  @override
  PartnerDocument id(String id) => this(id: id);

  @override
  PartnerDocument title(String title) => this(title: title);

  @override
  PartnerDocument sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  PartnerDocument createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerDocument(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerDocument(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerDocument call({
    Object? id = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return PartnerDocument(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $PartnerDocumentCopyWith on PartnerDocument {
  /// Returns a callable class that can be used as follows: `instanceOfPartnerDocument.copyWith(...)` or like so:`instanceOfPartnerDocument.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PartnerDocumentCWProxy get copyWith => _$PartnerDocumentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartnerDocument _$PartnerDocumentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PartnerDocument', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'title', 'sizeBytes', 'createdAt'],
      );
      final val = PartnerDocument(
        id: $checkedConvert('id', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PartnerDocumentToJson(PartnerDocument instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'sizeBytes': instance.sizeBytes,
      'createdAt': instance.createdAt.toIso8601String(),
    };
