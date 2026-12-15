//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/station_month_opex_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'station_month.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StationMonth {
  /// Returns a new [StationMonth] instance.
  StationMonth({

    required  this.stationId,

    required  this.number,

    required  this.month,

    required  this.revenue,

    required  this.opex,

    required  this.opexTotal,

    required  this.shareBase,

    required  this.partnerRateBp,

    required  this.partnerShare,

    required  this.closed,

    required  this.closedAt,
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


  final String number;



  @JsonKey(
    
    name: r'month',
    required: true,
    includeIfNull: false,
  )


  final String month;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'revenue',
    required: true,
    includeIfNull: false,
  )


  final int revenue;



  @JsonKey(
    
    name: r'opex',
    required: true,
    includeIfNull: false,
  )


  final List<StationMonthOpexInner> opex;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'opexTotal',
    required: true,
    includeIfNull: false,
  )


  final int opexTotal;



      /// Изменение суммы в тиынах, со знаком: плюс пополняет, минус списывает
  @JsonKey(
    
    name: r'shareBase',
    required: true,
    includeIfNull: false,
  )


  final int shareBase;



      /// null — станция ZEUS, доли нет
  @JsonKey(
    
    name: r'partnerRateBp',
    required: true,
    includeIfNull: true,
  )


  final int? partnerRateBp;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'partnerShare',
    required: true,
    includeIfNull: false,
  )


  final int partnerShare;



  @JsonKey(
    
    name: r'closed',
    required: true,
    includeIfNull: false,
  )


  final bool closed;



  @JsonKey(
    
    name: r'closedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? closedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StationMonth &&
      other.stationId == stationId &&
      other.number == number &&
      other.month == month &&
      other.revenue == revenue &&
      other.opex == opex &&
      other.opexTotal == opexTotal &&
      other.shareBase == shareBase &&
      other.partnerRateBp == partnerRateBp &&
      other.partnerShare == partnerShare &&
      other.closed == closed &&
      other.closedAt == closedAt;

    @override
    int get hashCode =>
        stationId.hashCode +
        number.hashCode +
        month.hashCode +
        revenue.hashCode +
        opex.hashCode +
        opexTotal.hashCode +
        shareBase.hashCode +
        (partnerRateBp == null ? 0 : partnerRateBp.hashCode) +
        partnerShare.hashCode +
        closed.hashCode +
        (closedAt == null ? 0 : closedAt.hashCode);

  factory StationMonth.fromJson(Map<String, dynamic> json) => _$StationMonthFromJson(json);

  Map<String, dynamic> toJson() => _$StationMonthToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

