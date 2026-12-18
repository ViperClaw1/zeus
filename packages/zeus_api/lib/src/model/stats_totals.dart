//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stats_totals.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StatsTotals {
  /// Returns a new [StatsTotals] instance.
  StatsTotals({

    required  this.revenue,

    required  this.energyWh,

    required  this.sessions,

    required  this.failedSessions,

    required  this.chargeSeconds,
  });

      /// Выручка — списано с клиентов за эти зарядки (проводки `revenue` в ledger)
          // minimum: 0
  @JsonKey(
    
    name: r'revenue',
    required: true,
    includeIfNull: false,
  )


  final int revenue;



      /// Отдано энергии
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



      /// Прерванные (`failed`): обрыв связи, отказ станции
  @JsonKey(
    
    name: r'failedSessions',
    required: true,
    includeIfNull: false,
  )


  final int failedSessions;



      /// Суммарное время зарядок, от старта до конца
  @JsonKey(
    
    name: r'chargeSeconds',
    required: true,
    includeIfNull: false,
  )


  final int chargeSeconds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StatsTotals &&
      other.revenue == revenue &&
      other.energyWh == energyWh &&
      other.sessions == sessions &&
      other.failedSessions == failedSessions &&
      other.chargeSeconds == chargeSeconds;

    @override
    int get hashCode =>
        revenue.hashCode +
        energyWh.hashCode +
        sessions.hashCode +
        failedSessions.hashCode +
        chargeSeconds.hashCode;

  factory StatsTotals.fromJson(Map<String, dynamic> json) => _$StatsTotalsFromJson(json);

  Map<String, dynamic> toJson() => _$StatsTotalsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

