// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_month.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StationMonthCWProxy {
  StationMonth stationId(String stationId);

  StationMonth number(String number);

  StationMonth month(String month);

  StationMonth revenue(int revenue);

  StationMonth opex(List<StationMonthOpexInner> opex);

  StationMonth opexTotal(int opexTotal);

  StationMonth shareBase(int shareBase);

  StationMonth partnerRateBp(int? partnerRateBp);

  StationMonth partnerShare(int partnerShare);

  StationMonth closed(bool closed);

  StationMonth closedAt(DateTime? closedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationMonth(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationMonth(...).copyWith(id: 12, name: "My name")
  /// ````
  StationMonth call({
    String stationId,
    String number,
    String month,
    int revenue,
    List<StationMonthOpexInner> opex,
    int opexTotal,
    int shareBase,
    int? partnerRateBp,
    int partnerShare,
    bool closed,
    DateTime? closedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStationMonth.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStationMonth.copyWith.fieldName(...)`
class _$StationMonthCWProxyImpl implements _$StationMonthCWProxy {
  const _$StationMonthCWProxyImpl(this._value);

  final StationMonth _value;

  @override
  StationMonth stationId(String stationId) => this(stationId: stationId);

  @override
  StationMonth number(String number) => this(number: number);

  @override
  StationMonth month(String month) => this(month: month);

  @override
  StationMonth revenue(int revenue) => this(revenue: revenue);

  @override
  StationMonth opex(List<StationMonthOpexInner> opex) => this(opex: opex);

  @override
  StationMonth opexTotal(int opexTotal) => this(opexTotal: opexTotal);

  @override
  StationMonth shareBase(int shareBase) => this(shareBase: shareBase);

  @override
  StationMonth partnerRateBp(int? partnerRateBp) =>
      this(partnerRateBp: partnerRateBp);

  @override
  StationMonth partnerShare(int partnerShare) =>
      this(partnerShare: partnerShare);

  @override
  StationMonth closed(bool closed) => this(closed: closed);

  @override
  StationMonth closedAt(DateTime? closedAt) => this(closedAt: closedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StationMonth(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StationMonth(...).copyWith(id: 12, name: "My name")
  /// ````
  StationMonth call({
    Object? stationId = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? month = const $CopyWithPlaceholder(),
    Object? revenue = const $CopyWithPlaceholder(),
    Object? opex = const $CopyWithPlaceholder(),
    Object? opexTotal = const $CopyWithPlaceholder(),
    Object? shareBase = const $CopyWithPlaceholder(),
    Object? partnerRateBp = const $CopyWithPlaceholder(),
    Object? partnerShare = const $CopyWithPlaceholder(),
    Object? closed = const $CopyWithPlaceholder(),
    Object? closedAt = const $CopyWithPlaceholder(),
  }) {
    return StationMonth(
      stationId: stationId == const $CopyWithPlaceholder()
          ? _value.stationId
          // ignore: cast_nullable_to_non_nullable
          : stationId as String,
      number: number == const $CopyWithPlaceholder()
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as String,
      month: month == const $CopyWithPlaceholder()
          ? _value.month
          // ignore: cast_nullable_to_non_nullable
          : month as String,
      revenue: revenue == const $CopyWithPlaceholder()
          ? _value.revenue
          // ignore: cast_nullable_to_non_nullable
          : revenue as int,
      opex: opex == const $CopyWithPlaceholder()
          ? _value.opex
          // ignore: cast_nullable_to_non_nullable
          : opex as List<StationMonthOpexInner>,
      opexTotal: opexTotal == const $CopyWithPlaceholder()
          ? _value.opexTotal
          // ignore: cast_nullable_to_non_nullable
          : opexTotal as int,
      shareBase: shareBase == const $CopyWithPlaceholder()
          ? _value.shareBase
          // ignore: cast_nullable_to_non_nullable
          : shareBase as int,
      partnerRateBp: partnerRateBp == const $CopyWithPlaceholder()
          ? _value.partnerRateBp
          // ignore: cast_nullable_to_non_nullable
          : partnerRateBp as int?,
      partnerShare: partnerShare == const $CopyWithPlaceholder()
          ? _value.partnerShare
          // ignore: cast_nullable_to_non_nullable
          : partnerShare as int,
      closed: closed == const $CopyWithPlaceholder()
          ? _value.closed
          // ignore: cast_nullable_to_non_nullable
          : closed as bool,
      closedAt: closedAt == const $CopyWithPlaceholder()
          ? _value.closedAt
          // ignore: cast_nullable_to_non_nullable
          : closedAt as DateTime?,
    );
  }
}

extension $StationMonthCopyWith on StationMonth {
  /// Returns a callable class that can be used as follows: `instanceOfStationMonth.copyWith(...)` or like so:`instanceOfStationMonth.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StationMonthCWProxy get copyWith => _$StationMonthCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationMonth _$StationMonthFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StationMonth', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'stationId',
      'number',
      'month',
      'revenue',
      'opex',
      'opexTotal',
      'shareBase',
      'partnerRateBp',
      'partnerShare',
      'closed',
      'closedAt',
    ],
  );
  final val = StationMonth(
    stationId: $checkedConvert('stationId', (v) => v as String),
    number: $checkedConvert('number', (v) => v as String),
    month: $checkedConvert('month', (v) => v as String),
    revenue: $checkedConvert('revenue', (v) => (v as num).toInt()),
    opex: $checkedConvert(
      'opex',
      (v) => (v as List<dynamic>)
          .map((e) => StationMonthOpexInner.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    opexTotal: $checkedConvert('opexTotal', (v) => (v as num).toInt()),
    shareBase: $checkedConvert('shareBase', (v) => (v as num).toInt()),
    partnerRateBp: $checkedConvert(
      'partnerRateBp',
      (v) => (v as num?)?.toInt(),
    ),
    partnerShare: $checkedConvert('partnerShare', (v) => (v as num).toInt()),
    closed: $checkedConvert('closed', (v) => v as bool),
    closedAt: $checkedConvert(
      'closedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$StationMonthToJson(StationMonth instance) =>
    <String, dynamic>{
      'stationId': instance.stationId,
      'number': instance.number,
      'month': instance.month,
      'revenue': instance.revenue,
      'opex': instance.opex.map((e) => e.toJson()).toList(),
      'opexTotal': instance.opexTotal,
      'shareBase': instance.shareBase,
      'partnerRateBp': instance.partnerRateBp,
      'partnerShare': instance.partnerShare,
      'closed': instance.closed,
      'closedAt': instance.closedAt?.toIso8601String(),
    };
