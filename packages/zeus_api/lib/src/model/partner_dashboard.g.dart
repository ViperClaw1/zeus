// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_dashboard.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PartnerDashboardCWProxy {
  PartnerDashboard from(DateTime from);

  PartnerDashboard revenue(int revenue);

  PartnerDashboard sessions(int sessions);

  PartnerDashboard energyWh(int energyWh);

  PartnerDashboard closedMonth(String? closedMonth);

  PartnerDashboard partnerShare(int partnerShare);

  PartnerDashboard owed(int owed);

  PartnerDashboard stationsOnline(int stationsOnline);

  PartnerDashboard stationsTotal(int stationsTotal);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerDashboard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerDashboard(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerDashboard call({
    DateTime from,
    int revenue,
    int sessions,
    int energyWh,
    String? closedMonth,
    int partnerShare,
    int owed,
    int stationsOnline,
    int stationsTotal,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPartnerDashboard.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPartnerDashboard.copyWith.fieldName(...)`
class _$PartnerDashboardCWProxyImpl implements _$PartnerDashboardCWProxy {
  const _$PartnerDashboardCWProxyImpl(this._value);

  final PartnerDashboard _value;

  @override
  PartnerDashboard from(DateTime from) => this(from: from);

  @override
  PartnerDashboard revenue(int revenue) => this(revenue: revenue);

  @override
  PartnerDashboard sessions(int sessions) => this(sessions: sessions);

  @override
  PartnerDashboard energyWh(int energyWh) => this(energyWh: energyWh);

  @override
  PartnerDashboard closedMonth(String? closedMonth) =>
      this(closedMonth: closedMonth);

  @override
  PartnerDashboard partnerShare(int partnerShare) =>
      this(partnerShare: partnerShare);

  @override
  PartnerDashboard owed(int owed) => this(owed: owed);

  @override
  PartnerDashboard stationsOnline(int stationsOnline) =>
      this(stationsOnline: stationsOnline);

  @override
  PartnerDashboard stationsTotal(int stationsTotal) =>
      this(stationsTotal: stationsTotal);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerDashboard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerDashboard(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerDashboard call({
    Object? from = const $CopyWithPlaceholder(),
    Object? revenue = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
    Object? closedMonth = const $CopyWithPlaceholder(),
    Object? partnerShare = const $CopyWithPlaceholder(),
    Object? owed = const $CopyWithPlaceholder(),
    Object? stationsOnline = const $CopyWithPlaceholder(),
    Object? stationsTotal = const $CopyWithPlaceholder(),
  }) {
    return PartnerDashboard(
      from: from == const $CopyWithPlaceholder()
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
      revenue: revenue == const $CopyWithPlaceholder()
          ? _value.revenue
          // ignore: cast_nullable_to_non_nullable
          : revenue as int,
      sessions: sessions == const $CopyWithPlaceholder()
          ? _value.sessions
          // ignore: cast_nullable_to_non_nullable
          : sessions as int,
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int,
      closedMonth: closedMonth == const $CopyWithPlaceholder()
          ? _value.closedMonth
          // ignore: cast_nullable_to_non_nullable
          : closedMonth as String?,
      partnerShare: partnerShare == const $CopyWithPlaceholder()
          ? _value.partnerShare
          // ignore: cast_nullable_to_non_nullable
          : partnerShare as int,
      owed: owed == const $CopyWithPlaceholder()
          ? _value.owed
          // ignore: cast_nullable_to_non_nullable
          : owed as int,
      stationsOnline: stationsOnline == const $CopyWithPlaceholder()
          ? _value.stationsOnline
          // ignore: cast_nullable_to_non_nullable
          : stationsOnline as int,
      stationsTotal: stationsTotal == const $CopyWithPlaceholder()
          ? _value.stationsTotal
          // ignore: cast_nullable_to_non_nullable
          : stationsTotal as int,
    );
  }
}

extension $PartnerDashboardCopyWith on PartnerDashboard {
  /// Returns a callable class that can be used as follows: `instanceOfPartnerDashboard.copyWith(...)` or like so:`instanceOfPartnerDashboard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PartnerDashboardCWProxy get copyWith => _$PartnerDashboardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartnerDashboard _$PartnerDashboardFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PartnerDashboard', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'from',
      'revenue',
      'sessions',
      'energyWh',
      'closedMonth',
      'partnerShare',
      'owed',
      'stationsOnline',
      'stationsTotal',
    ],
  );
  final val = PartnerDashboard(
    from: $checkedConvert('from', (v) => DateTime.parse(v as String)),
    revenue: $checkedConvert('revenue', (v) => (v as num).toInt()),
    sessions: $checkedConvert('sessions', (v) => (v as num).toInt()),
    energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
    closedMonth: $checkedConvert('closedMonth', (v) => v as String?),
    partnerShare: $checkedConvert('partnerShare', (v) => (v as num).toInt()),
    owed: $checkedConvert('owed', (v) => (v as num).toInt()),
    stationsOnline: $checkedConvert(
      'stationsOnline',
      (v) => (v as num).toInt(),
    ),
    stationsTotal: $checkedConvert('stationsTotal', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$PartnerDashboardToJson(PartnerDashboard instance) =>
    <String, dynamic>{
      'from': instance.from.toIso8601String(),
      'revenue': instance.revenue,
      'sessions': instance.sessions,
      'energyWh': instance.energyWh,
      'closedMonth': instance.closedMonth,
      'partnerShare': instance.partnerShare,
      'owed': instance.owed,
      'stationsOnline': instance.stationsOnline,
      'stationsTotal': instance.stationsTotal,
    };
