//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'station_month_opex_inner.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StationMonthOpexInner {
  /// Returns a new [StationMonthOpexInner] instance.
  StationMonthOpexInner({

    required  this.id,

    required  this.item,

    required  this.amount,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'item',
    required: true,
    includeIfNull: false,
  )


  final String item;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StationMonthOpexInner &&
      other.id == id &&
      other.item == item &&
      other.amount == amount &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        item.hashCode +
        amount.hashCode +
        createdAt.hashCode;

  factory StationMonthOpexInner.fromJson(Map<String, dynamic> json) => _$StationMonthOpexInnerFromJson(json);

  Map<String, dynamic> toJson() => _$StationMonthOpexInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

