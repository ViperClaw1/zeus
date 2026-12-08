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

    required  this.revenue,

    required  this.partnerShare,

     this.nextPayout,

    required  this.sessions,

    required  this.energyWh,

    required  this.stationsOnline,

    required  this.stationsTotal,
  });

      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'revenue',
    required: true,
    includeIfNull: false,
  )


  final int revenue;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'partnerShare',
    required: true,
    includeIfNull: false,
  )


  final int partnerShare;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'nextPayout',
    required: false,
    includeIfNull: false,
  )


  final int? nextPayout;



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
      other.revenue == revenue &&
      other.partnerShare == partnerShare &&
      other.nextPayout == nextPayout &&
      other.sessions == sessions &&
      other.energyWh == energyWh &&
      other.stationsOnline == stationsOnline &&
      other.stationsTotal == stationsTotal;

    @override
    int get hashCode =>
        revenue.hashCode +
        partnerShare.hashCode +
        nextPayout.hashCode +
        sessions.hashCode +
        energyWh.hashCode +
        stationsOnline.hashCode +
        stationsTotal.hashCode;

  factory PartnerDashboard.fromJson(Map<String, dynamic> json) => _$PartnerDashboardFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerDashboardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

