//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'wallet_transaction.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WalletTransaction {
  /// Returns a new [WalletTransaction] instance.
  WalletTransaction({

    required  this.id,

    required  this.type,

    required  this.amount,

    required  this.createdAt,

    required  this.sessionId,

    required  this.method,

    required  this.receiptUrl,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// `adjustment` — ручная корректировка (тестовые деньги на staging, исправления)
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final WalletTransactionTypeEnum type;



      /// Изменение суммы в тиынах, со знаком: плюс пополняет, минус списывает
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



      /// Зарядка — для `charging`
  @JsonKey(
    
    name: r'sessionId',
    required: true,
    includeIfNull: true,
  )


  final String? sessionId;



      /// Способ — для `topup`
  @JsonKey(
    
    name: r'method',
    required: true,
    includeIfNull: true,
  )


  final WalletTransactionMethodEnum? method;



      /// Фискальный чек зарядки — для `charging`; null, пока чек не выдан (обычно ≤ 1 мин)
  @JsonKey(
    
    name: r'receiptUrl',
    required: true,
    includeIfNull: true,
  )


  final String? receiptUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WalletTransaction &&
      other.id == id &&
      other.type == type &&
      other.amount == amount &&
      other.createdAt == createdAt &&
      other.sessionId == sessionId &&
      other.method == method &&
      other.receiptUrl == receiptUrl;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        amount.hashCode +
        createdAt.hashCode +
        (sessionId == null ? 0 : sessionId.hashCode) +
        (method == null ? 0 : method.hashCode) +
        (receiptUrl == null ? 0 : receiptUrl.hashCode);

  factory WalletTransaction.fromJson(Map<String, dynamic> json) => _$WalletTransactionFromJson(json);

  Map<String, dynamic> toJson() => _$WalletTransactionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// `adjustment` — ручная корректировка (тестовые деньги на staging, исправления)
enum WalletTransactionTypeEnum {
@JsonValue(r'topup')
topup(r'topup'),
@JsonValue(r'charging')
charging(r'charging'),
@JsonValue(r'refund')
refund(r'refund'),
@JsonValue(r'adjustment')
adjustment(r'adjustment');

const WalletTransactionTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


/// Способ — для `topup`
enum WalletTransactionMethodEnum {
@JsonValue(r'kaspi')
kaspi(r'kaspi'),
@JsonValue(r'card')
card(r'card');

const WalletTransactionMethodEnum(this.value);

final String value;

@override
String toString() => value;
}


