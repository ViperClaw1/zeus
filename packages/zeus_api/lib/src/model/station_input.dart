//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/tariff.dart';
import 'package:zeus_api/src/model/connector_input.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'station_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StationInput {
  /// Returns a new [StationInput] instance.
  StationInput({

    required  this.enabled,

    required  this.stationNo,

    required  this.name,

     this.address,

    required  this.lat,

    required  this.lon,

    required  this.ocppId,

     this.partnerId,

     this.partnerRateBp,

    required  this.tariff,

     this.barrierPhones,

    required  this.connectors,
  });

      /// Тумблер «Вкл» / «Станция активна». false — станция остаётся на карте как «Недоступна», старт зарядки запрещён
  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



      /// Номер станции; показывается как `number` («ZEUS #24»)
          // minimum: 1
  @JsonKey(
    
    name: r'stationNo',
    required: true,
    includeIfNull: false,
  )


  final int stationNo;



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



          // minimum: -90
          // maximum: 90
  @JsonKey(
    
    name: r'lat',
    required: true,
    includeIfNull: false,
  )


  final num lat;



          // minimum: -180
          // maximum: 180
  @JsonKey(
    
    name: r'lon',
    required: true,
    includeIfNull: false,
  )


  final num lon;



      /// chargeBoxId станции в CSMS
  @JsonKey(
    
    name: r'ocppId',
    required: true,
    includeIfNull: false,
  )


  final String ocppId;



      /// Владелец-партнёр; null — станция ZEUS
  @JsonKey(
    
    name: r'partnerId',
    required: false,
    includeIfNull: false,
  )


  final String? partnerId;



      /// Доля партнёра по договору от выручки станции за период за вычетом opex, базисные пункты (5000 = 50 %). Обязательна при `partnerId`, при `partnerId: null` должна быть null
          // minimum: 0
          // maximum: 10000
  @JsonKey(
    
    name: r'partnerRateBp',
    required: false,
    includeIfNull: false,
  )


  final int? partnerRateBp;



  @JsonKey(
    
    name: r'tariff',
    required: true,
    includeIfNull: false,
  )


  final Tariff tariff;



      /// Телефоны шлагбаума у станции; null или не передано — шлагбаума нет, [] — есть, номер ещё не известен
  @JsonKey(
    
    name: r'barrierPhones',
    required: false,
    includeIfNull: false,
  )


  final List<String>? barrierPhones;



  @JsonKey(
    
    name: r'connectors',
    required: true,
    includeIfNull: false,
  )


  final List<ConnectorInput> connectors;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StationInput &&
      other.enabled == enabled &&
      other.stationNo == stationNo &&
      other.name == name &&
      other.address == address &&
      other.lat == lat &&
      other.lon == lon &&
      other.ocppId == ocppId &&
      other.partnerId == partnerId &&
      other.partnerRateBp == partnerRateBp &&
      other.tariff == tariff &&
      other.barrierPhones == barrierPhones &&
      other.connectors == connectors;

    @override
    int get hashCode =>
        enabled.hashCode +
        stationNo.hashCode +
        name.hashCode +
        address.hashCode +
        lat.hashCode +
        lon.hashCode +
        ocppId.hashCode +
        (partnerId == null ? 0 : partnerId.hashCode) +
        (partnerRateBp == null ? 0 : partnerRateBp.hashCode) +
        tariff.hashCode +
        (barrierPhones == null ? 0 : barrierPhones.hashCode) +
        connectors.hashCode;

  factory StationInput.fromJson(Map<String, dynamic> json) => _$StationInputFromJson(json);

  Map<String, dynamic> toJson() => _$StationInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

