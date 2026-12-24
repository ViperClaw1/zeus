//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/session_client.dart';
import 'package:zeus_api/src/model/session_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_session.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSession {
  /// Returns a new [AdminSession] instance.
  AdminSession({

    required  this.id,

    required  this.status,

    required  this.stationId,

    required  this.connectorId,

    required  this.startedAt,

     this.endedAt,

     this.energyWh,

     this.powerW,

     this.socPercent,

     this.cost,

     this.holdAmount,

     this.stopReason,

     this.receiptUrl,

     this.refunded,

     this.failureReason,

    required  this.client,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final SessionStatus status;



  @JsonKey(
    
    name: r'stationId',
    required: true,
    includeIfNull: false,
  )


  final String stationId;



  @JsonKey(
    
    name: r'connectorId',
    required: true,
    includeIfNull: false,
  )


  final String connectorId;



  @JsonKey(
    
    name: r'startedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startedAt;



  @JsonKey(
    
    name: r'endedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? endedAt;



  @JsonKey(
    
    name: r'energyWh',
    required: false,
    includeIfNull: false,
  )


  final int? energyWh;



  @JsonKey(
    
    name: r'powerW',
    required: false,
    includeIfNull: false,
  )


  final int? powerW;



          // minimum: 0
          // maximum: 100
  @JsonKey(
    
    name: r'socPercent',
    required: false,
    includeIfNull: false,
  )


  final int? socPercent;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'cost',
    required: false,
    includeIfNull: false,
  )


  final int? cost;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'holdAmount',
    required: false,
    includeIfNull: false,
  )


  final int? holdAmount;



      /// Остановлена системой: `low_balance` — на балансе осталось около 100 ₸, `battery_full` — батарея 100%; у старых сессий — `limit_reached`. `holdAmount` — всегда 0 у сессий с 2026-12-19 (холда нет)
  @JsonKey(
    
    name: r'stopReason',
    required: false,
    includeIfNull: false,
  )


  final String? stopReason;



  @JsonKey(
    
    name: r'receiptUrl',
    required: false,
    includeIfNull: false,
  )


  final String? receiptUrl;



      /// Сколько уже вернули вручную; только в истории зарядок пользователя в админке
          // minimum: 0
  @JsonKey(
    
    name: r'refunded',
    required: false,
    includeIfNull: false,
  )


  final int? refunded;



      /// `station_rejected`, `station_unreachable`, `start_timeout`, `cancelled`, `station_offline` (станция офлайн > 10 мин, сессия на ручной проверке), `station_reset` (станция потеряла транзакцию: разъём свободен > 60 с без StopTransaction, ручная проверка)
  @JsonKey(
    
    name: r'failureReason',
    required: false,
    includeIfNull: false,
  )


  final String? failureReason;



      /// Кто заряжал; null — аккаунт удалён
  @JsonKey(
    
    name: r'client',
    required: true,
    includeIfNull: true,
  )


  final SessionClient? client;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminSession &&
      other.id == id &&
      other.status == status &&
      other.stationId == stationId &&
      other.connectorId == connectorId &&
      other.startedAt == startedAt &&
      other.endedAt == endedAt &&
      other.energyWh == energyWh &&
      other.powerW == powerW &&
      other.socPercent == socPercent &&
      other.cost == cost &&
      other.holdAmount == holdAmount &&
      other.stopReason == stopReason &&
      other.receiptUrl == receiptUrl &&
      other.refunded == refunded &&
      other.failureReason == failureReason &&
      other.client == client;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode +
        stationId.hashCode +
        connectorId.hashCode +
        startedAt.hashCode +
        (endedAt == null ? 0 : endedAt.hashCode) +
        energyWh.hashCode +
        powerW.hashCode +
        (socPercent == null ? 0 : socPercent.hashCode) +
        cost.hashCode +
        holdAmount.hashCode +
        (stopReason == null ? 0 : stopReason.hashCode) +
        (receiptUrl == null ? 0 : receiptUrl.hashCode) +
        refunded.hashCode +
        (failureReason == null ? 0 : failureReason.hashCode) +
        (client == null ? 0 : client.hashCode);

  factory AdminSession.fromJson(Map<String, dynamic> json) => _$AdminSessionFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

