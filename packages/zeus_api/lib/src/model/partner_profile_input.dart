//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_profile_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerProfileInput {
  /// Returns a new [PartnerProfileInput] instance.
  PartnerProfileInput({

    required  this.name,

    required  this.taxId,

    required  this.contactName,

    required  this.email,

    required  this.bankName,

    required  this.bankAccount,

    required  this.contractNumber,

    required  this.contractFrom,

    required  this.contractTo,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// БИН (Казахстан, 12 цифр) или ИНН (Кыргызстан, 14 цифр)
  @JsonKey(
    
    name: r'taxId',
    required: true,
    includeIfNull: false,
  )


  final String taxId;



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
    includeIfNull: false,
  )


  final String bankName;



      /// Счёт для выплат (IBAN), без пробелов
  @JsonKey(
    
    name: r'bankAccount',
    required: true,
    includeIfNull: false,
  )


  final String bankAccount;



  @JsonKey(
    
    name: r'contractNumber',
    required: true,
    includeIfNull: false,
  )


  final String contractNumber;



  @JsonKey(
    
    name: r'contractFrom',
    required: true,
    includeIfNull: false,
  )


  final DateTime contractFrom;



      /// null — бессрочный
  @JsonKey(
    
    name: r'contractTo',
    required: true,
    includeIfNull: true,
  )


  final DateTime? contractTo;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PartnerProfileInput &&
      other.name == name &&
      other.taxId == taxId &&
      other.contactName == contactName &&
      other.email == email &&
      other.bankName == bankName &&
      other.bankAccount == bankAccount &&
      other.contractNumber == contractNumber &&
      other.contractFrom == contractFrom &&
      other.contractTo == contractTo;

    @override
    int get hashCode =>
        name.hashCode +
        taxId.hashCode +
        (contactName == null ? 0 : contactName.hashCode) +
        (email == null ? 0 : email.hashCode) +
        bankName.hashCode +
        bankAccount.hashCode +
        contractNumber.hashCode +
        contractFrom.hashCode +
        (contractTo == null ? 0 : contractTo.hashCode);

  factory PartnerProfileInput.fromJson(Map<String, dynamic> json) => _$PartnerProfileInputFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerProfileInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

