//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/start_session_request_limit.dart';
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

    required  this.limit,
  });

  @JsonKey(
    
    name: r'connectorId',
    required: true,
    includeIfNull: false,
  )


  final String connectorId;



  @JsonKey(
    
    name: r'limit',
    required: true,
    includeIfNull: false,
  )


  final StartSessionRequestLimit limit;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StartSessionRequest &&
      other.connectorId == connectorId &&
      other.limit == limit;

    @override
    int get hashCode =>
        connectorId.hashCode +
        limit.hashCode;

  factory StartSessionRequest.fromJson(Map<String, dynamic> json) => _$StartSessionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$StartSessionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

