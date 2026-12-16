// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_profile_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PartnerProfileInputCWProxy {
  PartnerProfileInput name(String name);

  PartnerProfileInput taxId(String taxId);

  PartnerProfileInput contactName(String? contactName);

  PartnerProfileInput email(String? email);

  PartnerProfileInput bankName(String bankName);

  PartnerProfileInput bankAccount(String bankAccount);

  PartnerProfileInput contractNumber(String contractNumber);

  PartnerProfileInput contractFrom(DateTime contractFrom);

  PartnerProfileInput contractTo(DateTime? contractTo);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerProfileInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerProfileInput(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerProfileInput call({
    String name,
    String taxId,
    String? contactName,
    String? email,
    String bankName,
    String bankAccount,
    String contractNumber,
    DateTime contractFrom,
    DateTime? contractTo,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPartnerProfileInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPartnerProfileInput.copyWith.fieldName(...)`
class _$PartnerProfileInputCWProxyImpl implements _$PartnerProfileInputCWProxy {
  const _$PartnerProfileInputCWProxyImpl(this._value);

  final PartnerProfileInput _value;

  @override
  PartnerProfileInput name(String name) => this(name: name);

  @override
  PartnerProfileInput taxId(String taxId) => this(taxId: taxId);

  @override
  PartnerProfileInput contactName(String? contactName) =>
      this(contactName: contactName);

  @override
  PartnerProfileInput email(String? email) => this(email: email);

  @override
  PartnerProfileInput bankName(String bankName) => this(bankName: bankName);

  @override
  PartnerProfileInput bankAccount(String bankAccount) =>
      this(bankAccount: bankAccount);

  @override
  PartnerProfileInput contractNumber(String contractNumber) =>
      this(contractNumber: contractNumber);

  @override
  PartnerProfileInput contractFrom(DateTime contractFrom) =>
      this(contractFrom: contractFrom);

  @override
  PartnerProfileInput contractTo(DateTime? contractTo) =>
      this(contractTo: contractTo);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerProfileInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerProfileInput(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerProfileInput call({
    Object? name = const $CopyWithPlaceholder(),
    Object? taxId = const $CopyWithPlaceholder(),
    Object? contactName = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? bankName = const $CopyWithPlaceholder(),
    Object? bankAccount = const $CopyWithPlaceholder(),
    Object? contractNumber = const $CopyWithPlaceholder(),
    Object? contractFrom = const $CopyWithPlaceholder(),
    Object? contractTo = const $CopyWithPlaceholder(),
  }) {
    return PartnerProfileInput(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      taxId: taxId == const $CopyWithPlaceholder()
          ? _value.taxId
          // ignore: cast_nullable_to_non_nullable
          : taxId as String,
      contactName: contactName == const $CopyWithPlaceholder()
          ? _value.contactName
          // ignore: cast_nullable_to_non_nullable
          : contactName as String?,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
      bankName: bankName == const $CopyWithPlaceholder()
          ? _value.bankName
          // ignore: cast_nullable_to_non_nullable
          : bankName as String,
      bankAccount: bankAccount == const $CopyWithPlaceholder()
          ? _value.bankAccount
          // ignore: cast_nullable_to_non_nullable
          : bankAccount as String,
      contractNumber: contractNumber == const $CopyWithPlaceholder()
          ? _value.contractNumber
          // ignore: cast_nullable_to_non_nullable
          : contractNumber as String,
      contractFrom: contractFrom == const $CopyWithPlaceholder()
          ? _value.contractFrom
          // ignore: cast_nullable_to_non_nullable
          : contractFrom as DateTime,
      contractTo: contractTo == const $CopyWithPlaceholder()
          ? _value.contractTo
          // ignore: cast_nullable_to_non_nullable
          : contractTo as DateTime?,
    );
  }
}

extension $PartnerProfileInputCopyWith on PartnerProfileInput {
  /// Returns a callable class that can be used as follows: `instanceOfPartnerProfileInput.copyWith(...)` or like so:`instanceOfPartnerProfileInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PartnerProfileInputCWProxy get copyWith =>
      _$PartnerProfileInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartnerProfileInput _$PartnerProfileInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PartnerProfileInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'name',
          'taxId',
          'contactName',
          'email',
          'bankName',
          'bankAccount',
          'contractNumber',
          'contractFrom',
          'contractTo',
        ],
      );
      final val = PartnerProfileInput(
        name: $checkedConvert('name', (v) => v as String),
        taxId: $checkedConvert('taxId', (v) => v as String),
        contactName: $checkedConvert('contactName', (v) => v as String?),
        email: $checkedConvert('email', (v) => v as String?),
        bankName: $checkedConvert('bankName', (v) => v as String),
        bankAccount: $checkedConvert('bankAccount', (v) => v as String),
        contractNumber: $checkedConvert('contractNumber', (v) => v as String),
        contractFrom: $checkedConvert(
          'contractFrom',
          (v) => DateTime.parse(v as String),
        ),
        contractTo: $checkedConvert(
          'contractTo',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PartnerProfileInputToJson(
  PartnerProfileInput instance,
) => <String, dynamic>{
  'name': instance.name,
  'taxId': instance.taxId,
  'contactName': instance.contactName,
  'email': instance.email,
  'bankName': instance.bankName,
  'bankAccount': instance.bankAccount,
  'contractNumber': instance.contractNumber,
  'contractFrom': instance.contractFrom.toIso8601String(),
  'contractTo': instance.contractTo?.toIso8601String(),
};
