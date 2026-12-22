//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'topup.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Topup {
  /// Returns a new [Topup] instance.
  Topup({

    required  this.topupId,

    required  this.status,

    required  this.amount,

    required  this.createdAt,

     this.redirectUrl,

     this.failureCode,
  });

  @JsonKey(
    
    name: r'topupId',
    required: true,
    includeIfNull: false,
  )


  final String topupId;



      /// `succeeded` — деньги уже на балансе
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final TopupStatusEnum status;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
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



      /// Страница 3DS эквайера, только у `pending`
  @JsonKey(
    
    name: r'redirectUrl',
    required: false,
    includeIfNull: false,
  )


  final String? redirectUrl;



      /// Причина `failed` от эквайера: `declined`, `insufficient_funds`, `expired`…
  @JsonKey(
    
    name: r'failureCode',
    required: false,
    includeIfNull: false,
  )


  final String? failureCode;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Topup &&
      other.topupId == topupId &&
      other.status == status &&
      other.amount == amount &&
      other.createdAt == createdAt &&
      other.redirectUrl == redirectUrl &&
      other.failureCode == failureCode;

    @override
    int get hashCode =>
        topupId.hashCode +
        status.hashCode +
        amount.hashCode +
        createdAt.hashCode +
        redirectUrl.hashCode +
        failureCode.hashCode;

  factory Topup.fromJson(Map<String, dynamic> json) => _$TopupFromJson(json);

  Map<String, dynamic> toJson() => _$TopupToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// `succeeded` — деньги уже на балансе
enum TopupStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'succeeded')
succeeded(r'succeeded'),
@JsonValue(r'failed')
failed(r'failed');

const TopupStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


