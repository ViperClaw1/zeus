// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_dashboard.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PartnerDashboardCWProxy {
  PartnerDashboard revenue(int revenue);

  PartnerDashboard partnerShare(int partnerShare);

  PartnerDashboard nextPayout(int? nextPayout);

  PartnerDashboard sessions(int sessions);

  PartnerDashboard energyWh(int energyWh);

  PartnerDashboard stationsOnline(int stationsOnline);

  PartnerDashboard stationsTotal(int stationsTotal);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerDashboard(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerDashboard(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerDashboard call({
    int revenue,
    int partnerShare,
    int? nextPayout,
    int sessions,
    int energyWh,
    int stationsOnline,
    int stationsTotal,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPartnerDashboard.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPartnerDashboard.copyWith.fieldName(...)`
class _$PartnerDashboardCWProxyImpl implements _$PartnerDashboardCWProxy {
  const _$PartnerDashboardCWProxyImpl(this._value);

  final PartnerDashboard _value;

  @override
  PartnerDashboard revenue(int revenue) => this(revenue: revenue);

  @override
  PartnerDashboard partnerShare(int partnerShare) =>
      this(partnerShare: partnerShare);

  @override
  PartnerDashboard nextPayout(int? nextPayout) => this(nextPayout: nextPayout);

  @override
  PartnerDashboard sessions(int sessions) => this(sessions: sessions);

  @override
  PartnerDashboard energyWh(int energyWh) => this(energyWh: energyWh);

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
    Object? revenue = const $CopyWithPlaceholder(),
    Object? partnerShare = const $CopyWithPlaceholder(),
    Object? nextPayout = const $CopyWithPlaceholder(),
    Object? sessions = const $CopyWithPlaceholder(),
    Object? energyWh = const $CopyWithPlaceholder(),
    Object? stationsOnline = const $CopyWithPlaceholder(),
    Object? stationsTotal = const $CopyWithPlaceholder(),
  }) {
    return PartnerDashboard(
      revenue: revenue == const $CopyWithPlaceholder()
          ? _value.revenue
          // ignore: cast_nullable_to_non_nullable
          : revenue as int,
      partnerShare: partnerShare == const $CopyWithPlaceholder()
          ? _value.partnerShare
          // ignore: cast_nullable_to_non_nullable
          : partnerShare as int,
      nextPayout: nextPayout == const $CopyWithPlaceholder()
          ? _value.nextPayout
          // ignore: cast_nullable_to_non_nullable
          : nextPayout as int?,
      sessions: sessions == const $CopyWithPlaceholder()
          ? _value.sessions
          // ignore: cast_nullable_to_non_nullable
          : sessions as int,
      energyWh: energyWh == const $CopyWithPlaceholder()
          ? _value.energyWh
          // ignore: cast_nullable_to_non_nullable
          : energyWh as int,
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
      'revenue',
      'partnerShare',
      'sessions',
      'energyWh',
      'stationsOnline',
      'stationsTotal',
    ],
  );
  final val = PartnerDashboard(
    revenue: $checkedConvert('revenue', (v) => (v as num).toInt()),
    partnerShare: $checkedConvert('partnerShare', (v) => (v as num).toInt()),
    nextPayout: $checkedConvert('nextPayout', (v) => (v as num?)?.toInt()),
    sessions: $checkedConvert('sessions', (v) => (v as num).toInt()),
    energyWh: $checkedConvert('energyWh', (v) => (v as num).toInt()),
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
      'revenue': instance.revenue,
      'partnerShare': instance.partnerShare,
      'nextPayout': ?instance.nextPayout,
      'sessions': instance.sessions,
      'energyWh': instance.energyWh,
      'stationsOnline': instance.stationsOnline,
      'stationsTotal': instance.stationsTotal,
    };
