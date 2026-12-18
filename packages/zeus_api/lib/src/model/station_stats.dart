//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/station_stats_connectors_inner.dart';
import 'package:zeus_api/src/model/stats_bucket.dart';
import 'package:zeus_api/src/model/stats_totals.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'station_stats.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StationStats {
  /// Returns a new [StationStats] instance.
  StationStats({

    required  this.from,

    required  this.to,

    required  this.totals,

    required  this.previous,

    required  this.series,

    required  this.connectors,
  });

      /// Начало периода
  @JsonKey(
    
    name: r'from',
    required: true,
    includeIfNull: false,
  )


  final DateTime from;



      /// Конец периода (не включая)
  @JsonKey(
    
    name: r'to',
    required: true,
    includeIfNull: false,
  )


  final DateTime to;



  @JsonKey(
    
    name: r'totals',
    required: true,
    includeIfNull: false,
  )


  final StatsTotals totals;



      /// Тот же период до этого: вчера, прошлая неделя, месяц, год — для «+8 % к вчера»
  @JsonKey(
    
    name: r'previous',
    required: true,
    includeIfNull: false,
  )


  final StatsTotals previous;



      /// Все часы, дни или месяцы периода по порядку, пустые — с нулями
  @JsonKey(
    
    name: r'series',
    required: true,
    includeIfNull: false,
  )


  final List<StatsBucket> series;



      /// Все коннекторы станции по `ocppConnectorId`
  @JsonKey(
    
    name: r'connectors',
    required: true,
    includeIfNull: false,
  )


  final List<StationStatsConnectorsInner> connectors;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StationStats &&
      other.from == from &&
      other.to == to &&
      other.totals == totals &&
      other.previous == previous &&
      other.series == series &&
      other.connectors == connectors;

    @override
    int get hashCode =>
        from.hashCode +
        to.hashCode +
        totals.hashCode +
        previous.hashCode +
        series.hashCode +
        connectors.hashCode;

  factory StationStats.fromJson(Map<String, dynamic> json) => _$StationStatsFromJson(json);

  Map<String, dynamic> toJson() => _$StationStatsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

