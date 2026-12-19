// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditPageCWProxy {
  AuditPage items(List<AuditRecord> items);

  AuditPage nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditPage(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditPage call({List<AuditRecord> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditPage.copyWith.fieldName(...)`
class _$AuditPageCWProxyImpl implements _$AuditPageCWProxy {
  const _$AuditPageCWProxyImpl(this._value);

  final AuditPage _value;

  @override
  AuditPage items(List<AuditRecord> items) => this(items: items);

  @override
  AuditPage nextCursor(String? nextCursor) => this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditPage(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AuditPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AuditRecord>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AuditPageCopyWith on AuditPage {
  /// Returns a callable class that can be used as follows: `instanceOfAuditPage.copyWith(...)` or like so:`instanceOfAuditPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditPageCWProxy get copyWith => _$AuditPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditPage _$AuditPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AuditPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AuditRecord.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AuditPageToJson(AuditPage instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
