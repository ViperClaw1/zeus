//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'opex_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OpexInput {
  /// Returns a new [OpexInput] instance.
  OpexInput({

    required  this.item,

    required  this.amount,
  });

      /// Статья: обслуживание, поддержание, реклама… (перечень даст заказчик)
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





    @override
    bool operator ==(Object other) => identical(this, other) || other is OpexInput &&
      other.item == item &&
      other.amount == amount;

    @override
    int get hashCode =>
        item.hashCode +
        amount.hashCode;

  factory OpexInput.fromJson(Map<String, dynamic> json) => _$OpexInputFromJson(json);

  Map<String, dynamic> toJson() => _$OpexInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

