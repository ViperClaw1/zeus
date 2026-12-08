//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_ticket_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateTicketRequest {
  /// Returns a new [CreateTicketRequest] instance.
  CreateTicketRequest({

    required  this.text,

     this.sessionId,
  });

  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;



  @JsonKey(
    
    name: r'sessionId',
    required: false,
    includeIfNull: false,
  )


  final String? sessionId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateTicketRequest &&
      other.text == text &&
      other.sessionId == sessionId;

    @override
    int get hashCode =>
        text.hashCode +
        sessionId.hashCode;

  factory CreateTicketRequest.fromJson(Map<String, dynamic> json) => _$CreateTicketRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTicketRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

