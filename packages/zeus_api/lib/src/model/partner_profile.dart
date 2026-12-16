//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_profile.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerProfile {
  /// Returns a new [PartnerProfile] instance.
  PartnerProfile({

    required  this.name,

    required  this.phone,

    required  this.taxId,

    required  this.contactName,

    required  this.email,

    required  this.bankName,

    required  this.bankAccount,

    required  this.contractNumber,

    required  this.contractFrom,

    required  this.contractTo,

    required  this.stationsTotal,

    required  this.ratesBp,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



      /// `+7` (Казахстан) и 10 цифр или `+996` (Кыргызстан) и 9 цифр
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'taxId',
    required: true,
    includeIfNull: true,
  )


  final String? taxId;



  @JsonKey(
    
    name: r'contactName',
    required: true,
    includeIfNull: true,
  )


  final String? contactName;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: true,
  )


  final String? email;



  @JsonKey(
    
    name: r'bankName',
    required: true,
    includeIfNull: true,
  )


  final String? bankName;



      /// Партнёру — только последние 4 символа (`•••• 4417`), админу — целиком
  @JsonKey(
    
    name: r'bankAccount',
    required: true,
    includeIfNull: true,
  )


  final String? bankAccount;



  @JsonKey(
    
    name: r'contractNumber',
    required: true,
    includeIfNull: true,
  )


  final String? contractNumber;



  @JsonKey(
    
    name: r'contractFrom',
    required: true,
    includeIfNull: true,
  )


  final DateTime? contractFrom;



  @JsonKey(
    
    name: r'contractTo',
    required: true,
    includeIfNull: true,
  )


  final DateTime? contractTo;



      /// Станций партнёра
  @JsonKey(
    
    name: r'stationsTotal',
    required: true,
    includeIfNull: false,
  )


  final int stationsTotal;



      /// Разные ставки доли его станций, по возрастанию, базисные пункты (5000 = 50 %)
  @JsonKey(
    
    name: r'ratesBp',
    required: true,
    includeIfNull: false,
  )


  final List<int> ratesBp;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PartnerProfile &&
      other.name == name &&
      other.phone == phone &&
      other.taxId == taxId &&
      other.contactName == contactName &&
      other.email == email &&
      other.bankName == bankName &&
      other.bankAccount == bankAccount &&
      other.contractNumber == contractNumber &&
      other.contractFrom == contractFrom &&
      other.contractTo == contractTo &&
      other.stationsTotal == stationsTotal &&
      other.ratesBp == ratesBp;

    @override
    int get hashCode =>
        (name == null ? 0 : name.hashCode) +
        phone.hashCode +
        (taxId == null ? 0 : taxId.hashCode) +
        (contactName == null ? 0 : contactName.hashCode) +
        (email == null ? 0 : email.hashCode) +
        (bankName == null ? 0 : bankName.hashCode) +
        (bankAccount == null ? 0 : bankAccount.hashCode) +
        (contractNumber == null ? 0 : contractNumber.hashCode) +
        (contractFrom == null ? 0 : contractFrom.hashCode) +
        (contractTo == null ? 0 : contractTo.hashCode) +
        stationsTotal.hashCode +
        ratesBp.hashCode;

  factory PartnerProfile.fromJson(Map<String, dynamic> json) => _$PartnerProfileFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerProfileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

