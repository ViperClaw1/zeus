//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'refund.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Refund {
  /// Returns a new [Refund] instance.
  Refund({

    required  this.id,

    required  this.sessionId,

    required  this.amount,

    required  this.refunded,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'sessionId',
    required: true,
    includeIfNull: false,
  )


  final String sessionId;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



      /// Всего возвращено за зарядку, с этим возвратом
          // minimum: 0
  @JsonKey(
    
    name: r'refunded',
    required: true,
    includeIfNull: false,
  )


  final int refunded;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Refund &&
      other.id == id &&
      other.sessionId == sessionId &&
      other.amount == amount &&
      other.refunded == refunded &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        sessionId.hashCode +
        amount.hashCode +
        refunded.hashCode +
        createdAt.hashCode;

  factory Refund.fromJson(Map<String, dynamic> json) => _$RefundFromJson(json);

  Map<String, dynamic> toJson() => _$RefundToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

