//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/start_session_request_limit_one_of.dart';
import 'package:zeus_api/src/model/start_session_request_limit_one_of1.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'start_session_request_limit.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StartSessionRequestLimit {
  /// Returns a new [StartSessionRequestLimit] instance.
  StartSessionRequestLimit({

    required  this.amount,

    required  this.energyWh,
  });

      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



          // minimum: 1000
  @JsonKey(
    
    name: r'energyWh',
    required: true,
    includeIfNull: false,
  )


  final int energyWh;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StartSessionRequestLimit &&
      other.amount == amount &&
      other.energyWh == energyWh;

    @override
    int get hashCode =>
        amount.hashCode +
        energyWh.hashCode;

  factory StartSessionRequestLimit.fromJson(Map<String, dynamic> json) => _$StartSessionRequestLimitFromJson(json);

  Map<String, dynamic> toJson() => _$StartSessionRequestLimitToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

