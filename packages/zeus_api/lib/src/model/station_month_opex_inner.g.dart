// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_month_opex_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StationMonthOpexInnerCWProxy {
  StationMonthOpexInner id(String id);

  StationMonthOpexInner item(String item);

  StationMonthOpexInner amount(int amount);

  StationMonthOpexInner createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationMonthOpexInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationMonthOpexInner(...).copyWith(id: 12, name: "My name")
  /// ````
  StationMonthOpexInner call({
    String id,
    String item,
    int amount,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStationMonthOpexInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStationMonthOpexInner.copyWith.fieldName(...)`
class _$StationMonthOpexInnerCWProxyImpl
    implements _$StationMonthOpexInnerCWProxy {
  const _$StationMonthOpexInnerCWProxyImpl(this._value);

  final StationMonthOpexInner _value;

  @override
  StationMonthOpexInner id(String id) => this(id: id);

  @override
  StationMonthOpexInner item(String item) => this(item: item);

  @override
  StationMonthOpexInner amount(int amount) => this(amount: amount);

  @override
  StationMonthOpexInner createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationMonthOpexInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationMonthOpexInner(...).copyWith(id: 12, name: "My name")
  /// ````
  StationMonthOpexInner call({
    Object? id = const $CopyWithPlaceholder(),
    Object? item = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return StationMonthOpexInner(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      item: item == const $CopyWithPlaceholder()
          ? _value.item
          // ignore: cast_nullable_to_non_nullable
          : item as String,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $StationMonthOpexInnerCopyWith on StationMonthOpexInner {
  /// Returns a callable class that can be used as follows: `instanceOfStationMonthOpexInner.copyWith(...)` or like so:`instanceOfStationMonthOpexInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StationMonthOpexInnerCWProxy get copyWith =>
      _$StationMonthOpexInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationMonthOpexInner _$StationMonthOpexInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StationMonthOpexInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'item', 'amount', 'createdAt']);
  final val = StationMonthOpexInner(
    id: $checkedConvert('id', (v) => v as String),
    item: $checkedConvert('item', (v) => v as String),
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$StationMonthOpexInnerToJson(
  StationMonthOpexInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'item': instance.item,
  'amount': instance.amount,
  'createdAt': instance.createdAt.toIso8601String(),
};
