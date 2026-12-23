// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_session_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSessionPageCWProxy {
  AdminSessionPage items(List<AdminSession> items);

  AdminSessionPage nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSessionPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSessionPage(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSessionPage call({List<AdminSession> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminSessionPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminSessionPage.copyWith.fieldName(...)`
class _$AdminSessionPageCWProxyImpl implements _$AdminSessionPageCWProxy {
  const _$AdminSessionPageCWProxyImpl(this._value);

  final AdminSessionPage _value;

  @override
  AdminSessionPage items(List<AdminSession> items) => this(items: items);

  @override
  AdminSessionPage nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSessionPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSessionPage(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSessionPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminSessionPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminSession>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminSessionPageCopyWith on AdminSessionPage {
  /// Returns a callable class that can be used as follows: `instanceOfAdminSessionPage.copyWith(...)` or like so:`instanceOfAdminSessionPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSessionPageCWProxy get copyWith => _$AdminSessionPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSessionPage _$AdminSessionPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminSessionPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AdminSessionPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AdminSession.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminSessionPageToJson(AdminSessionPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
