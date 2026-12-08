//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'start_session_request_limit_one_of.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StartSessionRequestLimitOneOf {
  /// Returns a new [StartSessionRequestLimitOneOf] instance.
  StartSessionRequestLimitOneOf({

    required  this.amount,
  });

      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StartSessionRequestLimitOneOf &&
      other.amount == amount;

    @override
    int get hashCode =>
        amount.hashCode;

  factory StartSessionRequestLimitOneOf.fromJson(Map<String, dynamic> json) => _$StartSessionRequestLimitOneOfFromJson(json);

  Map<String, dynamic> toJson() => _$StartSessionRequestLimitOneOfToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

