//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'wallet.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Wallet {
  /// Returns a new [Wallet] instance.
  Wallet({

    required  this.balance,

    required  this.held,
  });

      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'balance',
    required: true,
    includeIfNull: false,
  )


  final int balance;



      /// Холд сессий до 2026-12-19; теперь 0
          // minimum: 0
  @JsonKey(
    
    name: r'held',
    required: true,
    includeIfNull: false,
  )


  final int held;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Wallet &&
      other.balance == balance &&
      other.held == held;

    @override
    int get hashCode =>
        balance.hashCode +
        held.hashCode;

  factory Wallet.fromJson(Map<String, dynamic> json) => _$WalletFromJson(json);

  Map<String, dynamic> toJson() => _$WalletToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

