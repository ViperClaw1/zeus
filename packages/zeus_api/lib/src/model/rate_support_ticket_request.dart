//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'rate_support_ticket_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RateSupportTicketRequest {
  /// Returns a new [RateSupportTicketRequest] instance.
  RateSupportTicketRequest({

    required  this.rating,
  });

          // minimum: 1
          // maximum: 5
  @JsonKey(
    
    name: r'rating',
    required: true,
    includeIfNull: false,
  )


  final int rating;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RateSupportTicketRequest &&
      other.rating == rating;

    @override
    int get hashCode =>
        rating.hashCode;

  factory RateSupportTicketRequest.fromJson(Map<String, dynamic> json) => _$RateSupportTicketRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RateSupportTicketRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

