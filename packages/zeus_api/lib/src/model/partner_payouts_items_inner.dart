//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_payouts_items_inner.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerPayoutsItemsInner {
  /// Returns a new [PartnerPayoutsItemsInner] instance.
  PartnerPayoutsItemsInner({

    required  this.id,

    required  this.amount,

    required  this.reference,

    required  this.paidOn,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



  @JsonKey(
    
    name: r'reference',
    required: true,
    includeIfNull: false,
  )


  final String reference;



  @JsonKey(
    
    name: r'paidOn',
    required: true,
    includeIfNull: false,
  )


  final DateTime paidOn;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PartnerPayoutsItemsInner &&
      other.id == id &&
      other.amount == amount &&
      other.reference == reference &&
      other.paidOn == paidOn &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        amount.hashCode +
        reference.hashCode +
        paidOn.hashCode +
        createdAt.hashCode;

  factory PartnerPayoutsItemsInner.fromJson(Map<String, dynamic> json) => _$PartnerPayoutsItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerPayoutsItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

