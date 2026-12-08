//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'start_session_request_limit_one_of1.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StartSessionRequestLimitOneOf1 {
  /// Returns a new [StartSessionRequestLimitOneOf1] instance.
  StartSessionRequestLimitOneOf1({

    required  this.energyWh,
  });

          // minimum: 1000
  @JsonKey(
    
    name: r'energyWh',
    required: true,
    includeIfNull: false,
  )


  final int energyWh;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StartSessionRequestLimitOneOf1 &&
      other.energyWh == energyWh;

    @override
    int get hashCode =>
        energyWh.hashCode;

  factory StartSessionRequestLimitOneOf1.fromJson(Map<String, dynamic> json) => _$StartSessionRequestLimitOneOf1FromJson(json);

  Map<String, dynamic> toJson() => _$StartSessionRequestLimitOneOf1ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

