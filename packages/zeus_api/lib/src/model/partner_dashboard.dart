//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_dashboard.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerDashboard {
  /// Returns a new [PartnerDashboard] instance.
  PartnerDashboard({

    required  this.from,

    required  this.revenue,

    required  this.sessions,

    required  this.energyWh,

    required  this.closedMonth,

    required  this.partnerShare,

    required  this.owed,

    required  this.stationsOnline,

    required  this.stationsTotal,
  });

      /// Начало периода
  @JsonKey(
    
    name: r'from',
    required: true,
    includeIfNull: false,
  )


  final DateTime from;



      /// Выручка своих станций — сессии, рассчитанные с `from`
          // minimum: 0
  @JsonKey(
    
    name: r'revenue',
    required: true,
    includeIfNull: false,
  )


  final int revenue;



      /// Число этих сессий
  @JsonKey(
    
    name: r'sessions',
    required: true,
    includeIfNull: false,
  )


  final int sessions;



      /// Энергия этих сессий
  @JsonKey(
    
    name: r'energyWh',
    required: true,
    includeIfNull: false,
  )


  final int energyWh;



      /// Последний закрытый месяц; null — закрытых нет
  @JsonKey(
    
    name: r'closedMonth',
    required: true,
    includeIfNull: true,
  )


  final String? closedMonth;



      /// Доля за `closedMonth` по всем станциям
          // minimum: 0
  @JsonKey(
    
    name: r'partnerShare',
    required: true,
    includeIfNull: false,
  )


  final int partnerShare;



      /// Начислено и ещё не выплачено: баланс partner_payable
          // minimum: 0
  @JsonKey(
    
    name: r'owed',
    required: true,
    includeIfNull: false,
  )


  final int owed;



  @JsonKey(
    
    name: r'stationsOnline',
    required: true,
    includeIfNull: false,
  )


  final int stationsOnline;



  @JsonKey(
    
    name: r'stationsTotal',
    required: true,
    includeIfNull: false,
  )


  final int stationsTotal;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PartnerDashboard &&
      other.from == from &&
      other.revenue == revenue &&
      other.sessions == sessions &&
      other.energyWh == energyWh &&
      other.closedMonth == closedMonth &&
      other.partnerShare == partnerShare &&
      other.owed == owed &&
      other.stationsOnline == stationsOnline &&
      other.stationsTotal == stationsTotal;

    @override
    int get hashCode =>
        from.hashCode +
        revenue.hashCode +
        sessions.hashCode +
        energyWh.hashCode +
        (closedMonth == null ? 0 : closedMonth.hashCode) +
        partnerShare.hashCode +
        owed.hashCode +
        stationsOnline.hashCode +
        stationsTotal.hashCode;

  factory PartnerDashboard.fromJson(Map<String, dynamic> json) => _$PartnerDashboardFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerDashboardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

