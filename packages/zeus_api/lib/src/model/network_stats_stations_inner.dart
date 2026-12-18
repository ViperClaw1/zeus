//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'network_stats_stations_inner.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NetworkStatsStationsInner {
  /// Returns a new [NetworkStatsStationsInner] instance.
  NetworkStatsStationsInner({

    required  this.stationId,

    required  this.number,

    required  this.name,

    required  this.address,

    required  this.revenue,

    required  this.energyWh,

    required  this.sessions,
  });

  @JsonKey(
    
    name: r'stationId',
    required: true,
    includeIfNull: false,
  )


  final String stationId;



  @JsonKey(
    
    name: r'number',
    required: true,
    includeIfNull: false,
  )


  final int number;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'address',
    required: true,
    includeIfNull: true,
  )


  final String? address;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'revenue',
    required: true,
    includeIfNull: false,
  )


  final int revenue;



  @JsonKey(
    
    name: r'energyWh',
    required: true,
    includeIfNull: false,
  )


  final int energyWh;



      /// Завершённые зарядки
  @JsonKey(
    
    name: r'sessions',
    required: true,
    includeIfNull: false,
  )


  final int sessions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NetworkStatsStationsInner &&
      other.stationId == stationId &&
      other.number == number &&
      other.name == name &&
      other.address == address &&
      other.revenue == revenue &&
      other.energyWh == energyWh &&
      other.sessions == sessions;

    @override
    int get hashCode =>
        stationId.hashCode +
        number.hashCode +
        name.hashCode +
        (address == null ? 0 : address.hashCode) +
        revenue.hashCode +
        energyWh.hashCode +
        sessions.hashCode;

  factory NetworkStatsStationsInner.fromJson(Map<String, dynamic> json) => _$NetworkStatsStationsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$NetworkStatsStationsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

