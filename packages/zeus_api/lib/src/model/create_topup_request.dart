//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_topup_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateTopupRequest {
  /// Returns a new [CreateTopupRequest] instance.
  CreateTopupRequest({

    required  this.amount,

     this.savedCardId,
  });

      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



  @JsonKey(
    
    name: r'savedCardId',
    required: false,
    includeIfNull: false,
  )


  final String? savedCardId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateTopupRequest &&
      other.amount == amount &&
      other.savedCardId == savedCardId;

    @override
    int get hashCode =>
        amount.hashCode +
        savedCardId.hashCode;

  factory CreateTopupRequest.fromJson(Map<String, dynamic> json) => _$CreateTopupRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTopupRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

