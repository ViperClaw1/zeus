//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/stats_bucket.dart';
import 'package:zeus_api/src/model/stats_totals.dart';
import 'package:zeus_api/src/model/network_stats_stations_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'network_stats.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NetworkStats {
  /// Returns a new [NetworkStats] instance.
  NetworkStats({

    required  this.from,

    required  this.to,

    required  this.totals,

    required  this.previous,

    required  this.series,

    required  this.stations,
  });

  @JsonKey(
    
    name: r'from',
    required: true,
    includeIfNull: false,
  )


  final DateTime from;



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



  @JsonKey(
    
    name: r'previous',
    required: true,
    includeIfNull: false,
  )


  final StatsTotals previous;



  @JsonKey(
    
    name: r'series',
    required: true,
    includeIfNull: false,
  )


  final List<StatsBucket> series;



      /// Все станции, по выручке за период — сверху больше; «Топ-5» — первые пять
  @JsonKey(
    
    name: r'stations',
    required: true,
    includeIfNull: false,
  )


  final List<NetworkStatsStationsInner> stations;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NetworkStats &&
      other.from == from &&
      other.to == to &&
      other.totals == totals &&
      other.previous == previous &&
      other.series == series &&
      other.stations == stations;

    @override
    int get hashCode =>
        from.hashCode +
        to.hashCode +
        totals.hashCode +
        previous.hashCode +
        series.hashCode +
        stations.hashCode;

  factory NetworkStats.fromJson(Map<String, dynamic> json) => _$NetworkStatsFromJson(json);

  Map<String, dynamic> toJson() => _$NetworkStatsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

