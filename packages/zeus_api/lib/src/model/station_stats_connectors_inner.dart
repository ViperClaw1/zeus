//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'station_stats_connectors_inner.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StationStatsConnectorsInner {
  /// Returns a new [StationStatsConnectorsInner] instance.
  StationStatsConnectorsInner({

    required  this.connectorId,

    required  this.ocppConnectorId,

    required  this.sessions,

    required  this.energyWh,
  });

  @JsonKey(
    
    name: r'connectorId',
    required: true,
    includeIfNull: false,
  )


  final String connectorId;



  @JsonKey(
    
    name: r'ocppConnectorId',
    required: true,
    includeIfNull: false,
  )


  final int ocppConnectorId;



      /// Завершённые зарядки
  @JsonKey(
    
    name: r'sessions',
    required: true,
    includeIfNull: false,
  )


  final int sessions;



  @JsonKey(
    
    name: r'energyWh',
    required: true,
    includeIfNull: false,
  )


  final int energyWh;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StationStatsConnectorsInner &&
      other.connectorId == connectorId &&
      other.ocppConnectorId == ocppConnectorId &&
      other.sessions == sessions &&
      other.energyWh == energyWh;

    @override
    int get hashCode =>
        connectorId.hashCode +
        ocppConnectorId.hashCode +
        sessions.hashCode +
        energyWh.hashCode;

  factory StationStatsConnectorsInner.fromJson(Map<String, dynamic> json) => _$StationStatsConnectorsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$StationStatsConnectorsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

