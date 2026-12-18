// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminUserPageCWProxy {
  AdminUserPage items(List<AdminUser> items);

  AdminUserPage total(int total);

  AdminUserPage counts(AdminUserPageCounts counts);

  AdminUserPage clientBalances(int clientBalances);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserPage(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserPage call({
    List<AdminUser> items,
    int total,
    AdminUserPageCounts counts,
    int clientBalances,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminUserPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminUserPage.copyWith.fieldName(...)`
class _$AdminUserPageCWProxyImpl implements _$AdminUserPageCWProxy {
  const _$AdminUserPageCWProxyImpl(this._value);

  final AdminUserPage _value;

  @override
  AdminUserPage items(List<AdminUser> items) => this(items: items);

  @override
  AdminUserPage total(int total) => this(total: total);

  @override
  AdminUserPage counts(AdminUserPageCounts counts) => this(counts: counts);

  @override
  AdminUserPage clientBalances(int clientBalances) =>
      this(clientBalances: clientBalances);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserPage(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
    Object? counts = const $CopyWithPlaceholder(),
    Object? clientBalances = const $CopyWithPlaceholder(),
  }) {
    return AdminUserPage(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminUser>,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
      counts: counts == const $CopyWithPlaceholder()
          ? _value.counts
          // ignore: cast_nullable_to_non_nullable
          : counts as AdminUserPageCounts,
      clientBalances: clientBalances == const $CopyWithPlaceholder()
          ? _value.clientBalances
          // ignore: cast_nullable_to_non_nullable
          : clientBalances as int,
    );
  }
}

extension $AdminUserPageCopyWith on AdminUserPage {
  /// Returns a callable class that can be used as follows: `instanceOfAdminUserPage.copyWith(...)` or like so:`instanceOfAdminUserPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminUserPageCWProxy get copyWith => _$AdminUserPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUserPage _$AdminUserPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminUserPage', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['items', 'total', 'counts', 'clientBalances'],
      );
      final val = AdminUserPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AdminUser.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
        counts: $checkedConvert(
          'counts',
          (v) => AdminUserPageCounts.fromJson(v as Map<String, dynamic>),
        ),
        clientBalances: $checkedConvert(
          'clientBalances',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminUserPageToJson(AdminUserPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'total': instance.total,
      'counts': instance.counts.toJson(),
      'clientBalances': instance.clientBalances,
    };
