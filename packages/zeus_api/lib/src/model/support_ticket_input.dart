//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/support_topic.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'support_ticket_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SupportTicketInput {
  /// Returns a new [SupportTicketInput] instance.
  SupportTicketInput({

     this.topic,

     this.sessionId,
  });

      /// По умолчанию `other`
  @JsonKey(
    
    name: r'topic',
    required: false,
    includeIfNull: false,
  )


  final SupportTopic? topic;



      /// Своя зарядка, о которой вопрос
  @JsonKey(
    
    name: r'sessionId',
    required: false,
    includeIfNull: false,
  )


  final String? sessionId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SupportTicketInput &&
      other.topic == topic &&
      other.sessionId == sessionId;

    @override
    int get hashCode =>
        topic.hashCode +
        sessionId.hashCode;

  factory SupportTicketInput.fromJson(Map<String, dynamic> json) => _$SupportTicketInputFromJson(json);

  Map<String, dynamic> toJson() => _$SupportTicketInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

