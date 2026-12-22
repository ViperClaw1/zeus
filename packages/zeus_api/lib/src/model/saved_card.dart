//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved_card.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavedCard {
  /// Returns a new [SavedCard] instance.
  SavedCard({

    required  this.id,

    required  this.brand,

    required  this.last4,

     this.bankName,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'brand',
    required: true,
    includeIfNull: false,
  )


  final SavedCardBrandEnum brand;



  @JsonKey(
    
    name: r'last4',
    required: true,
    includeIfNull: false,
  )


  final String last4;



      /// Банк-эмитент, если эквайер его сообщает (Kaspi Gold, Halyk Bonus…)
  @JsonKey(
    
    name: r'bankName',
    required: false,
    includeIfNull: false,
  )


  final String? bankName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SavedCard &&
      other.id == id &&
      other.brand == brand &&
      other.last4 == last4 &&
      other.bankName == bankName;

    @override
    int get hashCode =>
        id.hashCode +
        brand.hashCode +
        last4.hashCode +
        (bankName == null ? 0 : bankName.hashCode);

  factory SavedCard.fromJson(Map<String, dynamic> json) => _$SavedCardFromJson(json);

  Map<String, dynamic> toJson() => _$SavedCardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum SavedCardBrandEnum {
@JsonValue(r'visa')
visa(r'visa'),
@JsonValue(r'mastercard')
mastercard(r'mastercard'),
@JsonValue(r'unionpay')
unionpay(r'unionpay'),
@JsonValue(r'other')
other(r'other');

const SavedCardBrandEnum(this.value);

final String value;

@override
String toString() => value;
}


