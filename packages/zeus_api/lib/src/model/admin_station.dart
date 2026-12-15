//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/connector.dart';
import 'package:zeus_api/src/model/admin_station_all_of_active_sessions.dart';
import 'package:zeus_api/src/model/tariff.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_station.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminStation {
  /// Returns a new [AdminStation] instance.
  AdminStation({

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

     this.photos,

    required  this.tariff,

    required  this.barrierPhones,

    required  this.stationNo,

    required  this.ocppId,

    required  this.partnerId,

    required  this.partnerName,

    required  this.partnerRateBp,

    required  this.activeSessions,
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



  @JsonKey(
    
    name: r'photos',
    required: false,
    includeIfNull: false,
  )


  final List<String>? photos;



  @JsonKey(
    
    name: r'tariff',
    required: true,
    includeIfNull: false,
  )


  final Tariff tariff;



      /// Телефоны шлагбаума: звонок открывает въезд. null — шлагбаума нет (кнопки нет), [] — есть, номер ещё не добавлен
  @JsonKey(
    
    name: r'barrierPhones',
    required: true,
    includeIfNull: true,
  )


  final List<String>? barrierPhones;



  @JsonKey(
    
    name: r'stationNo',
    required: true,
    includeIfNull: false,
  )


  final int stationNo;



  @JsonKey(
    
    name: r'ocppId',
    required: true,
    includeIfNull: false,
  )


  final String ocppId;



  @JsonKey(
    
    name: r'partnerId',
    required: true,
    includeIfNull: true,
  )


  final String? partnerId;



      /// Название компании партнёра (если не задано — его телефон); null — станция ZEUS. Для колонки и фильтра «Владелец»
  @JsonKey(
    
    name: r'partnerName',
    required: true,
    includeIfNull: true,
  )


  final String? partnerName;



  @JsonKey(
    
    name: r'partnerRateBp',
    required: true,
    includeIfNull: true,
  )


  final int? partnerRateBp;



      /// Идущие зарядки — для подтверждения перезагрузки («Сейчас идёт 1 зарядка (коннектор 1, 24 мин)»). Номер коннектора — по `connectorId` из `connectors`
  @JsonKey(
    
    name: r'activeSessions',
    required: true,
    includeIfNull: false,
  )


  final List<AdminStationAllOfActiveSessions> activeSessions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminStation &&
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
      other.connectors == connectors &&
      other.photos == photos &&
      other.tariff == tariff &&
      other.barrierPhones == barrierPhones &&
      other.stationNo == stationNo &&
      other.ocppId == ocppId &&
      other.partnerId == partnerId &&
      other.partnerName == partnerName &&
      other.partnerRateBp == partnerRateBp &&
      other.activeSessions == activeSessions;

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
        connectors.hashCode +
        photos.hashCode +
        tariff.hashCode +
        (barrierPhones == null ? 0 : barrierPhones.hashCode) +
        stationNo.hashCode +
        ocppId.hashCode +
        (partnerId == null ? 0 : partnerId.hashCode) +
        (partnerName == null ? 0 : partnerName.hashCode) +
        (partnerRateBp == null ? 0 : partnerRateBp.hashCode) +
        activeSessions.hashCode;

  factory AdminStation.fromJson(Map<String, dynamic> json) => _$AdminStationFromJson(json);

  Map<String, dynamic> toJson() => _$AdminStationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

