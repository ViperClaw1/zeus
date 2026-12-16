// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_profile.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PartnerProfileCWProxy {
  PartnerProfile name(String? name);

  PartnerProfile phone(String phone);

  PartnerProfile taxId(String? taxId);

  PartnerProfile contactName(String? contactName);

  PartnerProfile email(String? email);

  PartnerProfile bankName(String? bankName);

  PartnerProfile bankAccount(String? bankAccount);

  PartnerProfile contractNumber(String? contractNumber);

  PartnerProfile contractFrom(DateTime? contractFrom);

  PartnerProfile contractTo(DateTime? contractTo);

  PartnerProfile stationsTotal(int stationsTotal);

  PartnerProfile ratesBp(List<int> ratesBp);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerProfile(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerProfile call({
    String? name,
    String phone,
    String? taxId,
    String? contactName,
    String? email,
    String? bankName,
    String? bankAccount,
    String? contractNumber,
    DateTime? contractFrom,
    DateTime? contractTo,
    int stationsTotal,
    List<int> ratesBp,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPartnerProfile.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPartnerProfile.copyWith.fieldName(...)`
class _$PartnerProfileCWProxyImpl implements _$PartnerProfileCWProxy {
  const _$PartnerProfileCWProxyImpl(this._value);

  final PartnerProfile _value;

  @override
  PartnerProfile name(String? name) => this(name: name);

  @override
  PartnerProfile phone(String phone) => this(phone: phone);

  @override
  PartnerProfile taxId(String? taxId) => this(taxId: taxId);

  @override
  PartnerProfile contactName(String? contactName) =>
      this(contactName: contactName);

  @override
  PartnerProfile email(String? email) => this(email: email);

  @override
  PartnerProfile bankName(String? bankName) => this(bankName: bankName);

  @override
  PartnerProfile bankAccount(String? bankAccount) =>
      this(bankAccount: bankAccount);

  @override
  PartnerProfile contractNumber(String? contractNumber) =>
      this(contractNumber: contractNumber);

  @override
  PartnerProfile contractFrom(DateTime? contractFrom) =>
      this(contractFrom: contractFrom);

  @override
  PartnerProfile contractTo(DateTime? contractTo) =>
      this(contractTo: contractTo);

  @override
  PartnerProfile stationsTotal(int stationsTotal) =>
      this(stationsTotal: stationsTotal);

  @override
  PartnerProfile ratesBp(List<int> ratesBp) => this(ratesBp: ratesBp);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PartnerProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PartnerProfile(...).copyWith(id: 12, name: "My name")
  /// ````
  PartnerProfile call({
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? taxId = const $CopyWithPlaceholder(),
    Object? contactName = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? bankName = const $CopyWithPlaceholder(),
    Object? bankAccount = const $CopyWithPlaceholder(),
    Object? contractNumber = const $CopyWithPlaceholder(),
    Object? contractFrom = const $CopyWithPlaceholder(),
    Object? contractTo = const $CopyWithPlaceholder(),
    Object? stationsTotal = const $CopyWithPlaceholder(),
    Object? ratesBp = const $CopyWithPlaceholder(),
  }) {
    return PartnerProfile(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      taxId: taxId == const $CopyWithPlaceholder()
          ? _value.taxId
          // ignore: cast_nullable_to_non_nullable
          : taxId as String?,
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
          : bankName as String?,
      bankAccount: bankAccount == const $CopyWithPlaceholder()
          ? _value.bankAccount
          // ignore: cast_nullable_to_non_nullable
          : bankAccount as String?,
      contractNumber: contractNumber == const $CopyWithPlaceholder()
          ? _value.contractNumber
          // ignore: cast_nullable_to_non_nullable
          : contractNumber as String?,
      contractFrom: contractFrom == const $CopyWithPlaceholder()
          ? _value.contractFrom
          // ignore: cast_nullable_to_non_nullable
          : contractFrom as DateTime?,
      contractTo: contractTo == const $CopyWithPlaceholder()
          ? _value.contractTo
          // ignore: cast_nullable_to_non_nullable
          : contractTo as DateTime?,
      stationsTotal: stationsTotal == const $CopyWithPlaceholder()
          ? _value.stationsTotal
          // ignore: cast_nullable_to_non_nullable
          : stationsTotal as int,
      ratesBp: ratesBp == const $CopyWithPlaceholder()
          ? _value.ratesBp
          // ignore: cast_nullable_to_non_nullable
          : ratesBp as List<int>,
    );
  }
}

extension $PartnerProfileCopyWith on PartnerProfile {
  /// Returns a callable class that can be used as follows: `instanceOfPartnerProfile.copyWith(...)` or like so:`instanceOfPartnerProfile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PartnerProfileCWProxy get copyWith => _$PartnerProfileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartnerProfile _$PartnerProfileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PartnerProfile', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'name',
          'phone',
          'taxId',
          'contactName',
          'email',
          'bankName',
          'bankAccount',
          'contractNumber',
          'contractFrom',
          'contractTo',
          'stationsTotal',
          'ratesBp',
        ],
      );
      final val = PartnerProfile(
        name: $checkedConvert('name', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String),
        taxId: $checkedConvert('taxId', (v) => v as String?),
        contactName: $checkedConvert('contactName', (v) => v as String?),
        email: $checkedConvert('email', (v) => v as String?),
        bankName: $checkedConvert('bankName', (v) => v as String?),
        bankAccount: $checkedConvert('bankAccount', (v) => v as String?),
        contractNumber: $checkedConvert('contractNumber', (v) => v as String?),
        contractFrom: $checkedConvert(
          'contractFrom',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        contractTo: $checkedConvert(
          'contractTo',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        stationsTotal: $checkedConvert(
          'stationsTotal',
          (v) => (v as num).toInt(),
        ),
        ratesBp: $checkedConvert(
          'ratesBp',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PartnerProfileToJson(PartnerProfile instance) =>
    <String, dynamic>{
      'name': instance.name,
      'phone': instance.phone,
      'taxId': instance.taxId,
      'contactName': instance.contactName,
      'email': instance.email,
      'bankName': instance.bankName,
      'bankAccount': instance.bankAccount,
      'contractNumber': instance.contractNumber,
      'contractFrom': instance.contractFrom?.toIso8601String(),
      'contractTo': instance.contractTo?.toIso8601String(),
      'stationsTotal': instance.stationsTotal,
      'ratesBp': instance.ratesBp,
    };
