//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payout_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PayoutInput {
  /// Returns a new [PayoutInput] instance.
  PayoutInput({

    required  this.amount,

    required  this.reference,

    required  this.paidOn,
  });

      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



      /// Номер платёжного поручения
  @JsonKey(
    
    name: r'reference',
    required: true,
    includeIfNull: false,
  )


  final String reference;



      /// Дата перевода
  @JsonKey(
    
    name: r'paidOn',
    required: true,
    includeIfNull: false,
  )


  final DateTime paidOn;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PayoutInput &&
      other.amount == amount &&
      other.reference == reference &&
      other.paidOn == paidOn;

    @override
    int get hashCode =>
        amount.hashCode +
        reference.hashCode +
        paidOn.hashCode;

  factory PayoutInput.fromJson(Map<String, dynamic> json) => _$PayoutInputFromJson(json);

  Map<String, dynamic> toJson() => _$PayoutInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

