//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'start_session_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StartSessionRequest {
  /// Returns a new [StartSessionRequest] instance.
  StartSessionRequest({

    required  this.connectorId,
  });

  @JsonKey(
    
    name: r'connectorId',
    required: true,
    includeIfNull: false,
  )


  final String connectorId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StartSessionRequest &&
      other.connectorId == connectorId;

    @override
    int get hashCode =>
        connectorId.hashCode;

  factory StartSessionRequest.fromJson(Map<String, dynamic> json) => _$StartSessionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$StartSessionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

