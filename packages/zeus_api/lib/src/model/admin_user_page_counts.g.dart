// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_page_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminUserPageCountsCWProxy {
  AdminUserPageCounts client(int client);

  AdminUserPageCounts partner(int partner);

  AdminUserPageCounts admin(int admin);

  AdminUserPageCounts accountant(int accountant);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserPageCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserPageCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserPageCounts call({
    int client,
    int partner,
    int admin,
    int accountant,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminUserPageCounts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminUserPageCounts.copyWith.fieldName(...)`
class _$AdminUserPageCountsCWProxyImpl implements _$AdminUserPageCountsCWProxy {
  const _$AdminUserPageCountsCWProxyImpl(this._value);

  final AdminUserPageCounts _value;

  @override
  AdminUserPageCounts client(int client) => this(client: client);

  @override
  AdminUserPageCounts partner(int partner) => this(partner: partner);

  @override
  AdminUserPageCounts admin(int admin) => this(admin: admin);

  @override
  AdminUserPageCounts accountant(int accountant) =>
      this(accountant: accountant);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminUserPageCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminUserPageCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminUserPageCounts call({
    Object? client = const $CopyWithPlaceholder(),
    Object? partner = const $CopyWithPlaceholder(),
    Object? admin = const $CopyWithPlaceholder(),
    Object? accountant = const $CopyWithPlaceholder(),
  }) {
    return AdminUserPageCounts(
      client: client == const $CopyWithPlaceholder()
          ? _value.client
          // ignore: cast_nullable_to_non_nullable
          : client as int,
      partner: partner == const $CopyWithPlaceholder()
          ? _value.partner
          // ignore: cast_nullable_to_non_nullable
          : partner as int,
      admin: admin == const $CopyWithPlaceholder()
          ? _value.admin
          // ignore: cast_nullable_to_non_nullable
          : admin as int,
      accountant: accountant == const $CopyWithPlaceholder()
          ? _value.accountant
          // ignore: cast_nullable_to_non_nullable
          : accountant as int,
    );
  }
}

extension $AdminUserPageCountsCopyWith on AdminUserPageCounts {
  /// Returns a callable class that can be used as follows: `instanceOfAdminUserPageCounts.copyWith(...)` or like so:`instanceOfAdminUserPageCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminUserPageCountsCWProxy get copyWith =>
      _$AdminUserPageCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUserPageCounts _$AdminUserPageCountsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminUserPageCounts', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['client', 'partner', 'admin', 'accountant'],
      );
      final val = AdminUserPageCounts(
        client: $checkedConvert('client', (v) => (v as num).toInt()),
        partner: $checkedConvert('partner', (v) => (v as num).toInt()),
        admin: $checkedConvert('admin', (v) => (v as num).toInt()),
        accountant: $checkedConvert('accountant', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AdminUserPageCountsToJson(
  AdminUserPageCounts instance,
) => <String, dynamic>{
  'client': instance.client,
  'partner': instance.partner,
  'admin': instance.admin,
  'accountant': instance.accountant,
};
