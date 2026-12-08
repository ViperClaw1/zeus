//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_refund_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateRefundRequest {
  /// Returns a new [CreateRefundRequest] instance.
  CreateRefundRequest({

    required  this.sessionId,

    required  this.amount,

    required  this.reason,
  });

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



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateRefundRequest &&
      other.sessionId == sessionId &&
      other.amount == amount &&
      other.reason == reason;

    @override
    int get hashCode =>
        sessionId.hashCode +
        amount.hashCode +
        reason.hashCode;

  factory CreateRefundRequest.fromJson(Map<String, dynamic> json) => _$CreateRefundRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateRefundRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

