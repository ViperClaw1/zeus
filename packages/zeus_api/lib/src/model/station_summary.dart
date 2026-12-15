//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/connector.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'station_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StationSummary {
  /// Returns a new [StationSummary] instance.
  StationSummary({

    required  this.id,

    required  this.number,

    required  this.name,

     this.address,

    required  this.lat,

    required  this.lon,

    required  this.online,

    required  this.enabled,

    required  this.maxPowerKw,

    required  this.availableConnectors,

    required  this.totalConnectors,

    required  this.connectors,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'number',
    required: true,
    includeIfNull: false,
  )


  final String number;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'address',
    required: false,
    includeIfNull: false,
  )


  final String? address;



  @JsonKey(
    
    name: r'lat',
    required: true,
    includeIfNull: false,
  )


  final num lat;



  @JsonKey(
    
    name: r'lon',
    required: true,
    includeIfNull: false,
  )


  final num lon;



  @JsonKey(
    
    name: r'online',
    required: true,
    includeIfNull: false,
  )


  final bool online;



      /// false — выключена в админке: показывать «Недоступна», как и при `online: false`; `availableConnectors` = 0, коннекторы `unavailable`
  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



  @JsonKey(
    
    name: r'maxPowerKw',
    required: true,
    includeIfNull: false,
  )


  final num maxPowerKw;



  @JsonKey(
    
    name: r'availableConnectors',
    required: true,
    includeIfNull: false,
  )


  final int availableConnectors;



  @JsonKey(
    
    name: r'totalConnectors',
    required: true,
    includeIfNull: false,
  )


  final int totalConnectors;



      /// Нужны клиенту для фильтров карты (тип, «Быстрая», свободный коннектор) — фильтрация на клиенте, в т. ч. по событиям `station.status`
  @JsonKey(
    
    name: r'connectors',
    required: true,
    includeIfNull: false,
  )


  final List<Connector> connectors;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StationSummary &&
      other.id == id &&
      other.number == number &&
      other.name == name &&
      other.address == address &&
      other.lat == lat &&
      other.lon == lon &&
      other.online == online &&
      other.enabled == enabled &&
      other.maxPowerKw == maxPowerKw &&
      other.availableConnectors == availableConnectors &&
      other.totalConnectors == totalConnectors &&
      other.connectors == connectors;

    @override
    int get hashCode =>
        id.hashCode +
        number.hashCode +
        name.hashCode +
        address.hashCode +
        lat.hashCode +
        lon.hashCode +
        online.hashCode +
        enabled.hashCode +
        maxPowerKw.hashCode +
        availableConnectors.hashCode +
        totalConnectors.hashCode +
        connectors.hashCode;

  factory StationSummary.fromJson(Map<String, dynamic> json) => _$StationSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$StationSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

