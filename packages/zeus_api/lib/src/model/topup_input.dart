//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'topup_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TopupInput {
  /// Returns a new [TopupInput] instance.
  TopupInput({

    required  this.amount,

     this.savedCardId,

     this.saveCard = false,
  });

      /// От 10 000 до 20 000 000 тиынов (100–200 000 ₸), иначе 400 `amount_out_of_range`
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



      /// Сохранённая карта; без неё — новая карта
  @JsonKey(
    
    name: r'savedCardId',
    required: false,
    includeIfNull: false,
  )


  final String? savedCardId;



      /// Новую карту сохранить после оплаты; с `savedCardId` не учитывается
  @JsonKey(
    defaultValue: false,
    name: r'saveCard',
    required: false,
    includeIfNull: false,
  )


  final bool? saveCard;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TopupInput &&
      other.amount == amount &&
      other.savedCardId == savedCardId &&
      other.saveCard == saveCard;

    @override
    int get hashCode =>
        amount.hashCode +
        savedCardId.hashCode +
        saveCard.hashCode;

  factory TopupInput.fromJson(Map<String, dynamic> json) => _$TopupInputFromJson(json);

  Map<String, dynamic> toJson() => _$TopupInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

