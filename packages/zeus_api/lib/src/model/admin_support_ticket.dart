//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/admin_support_ticket_all_of_user.dart';
import 'package:zeus_api/src/model/support_topic.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_support_ticket.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSupportTicket {
  /// Returns a new [AdminSupportTicket] instance.
  AdminSupportTicket({

    required  this.id,

    required  this.status,

    required  this.topic,

     this.sessionId,

    required  this.createdAt,

    required  this.closedAt,

    required  this.lastMessageAt,

    required  this.rating,

    required  this.user,

    required  this.subject,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final AdminSupportTicketStatusEnum status;



  @JsonKey(
    
    name: r'topic',
    required: true,
    includeIfNull: false,
  )


  final SupportTopic topic;



  @JsonKey(
    
    name: r'sessionId',
    required: false,
    includeIfNull: false,
  )


  final String? sessionId;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'closedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? closedAt;



  @JsonKey(
    
    name: r'lastMessageAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastMessageAt;



          // minimum: 1
          // maximum: 5
  @JsonKey(
    
    name: r'rating',
    required: true,
    includeIfNull: true,
  )


  final int? rating;



  @JsonKey(
    
    name: r'user',
    required: true,
    includeIfNull: false,
  )


  final AdminSupportTicketAllOfUser user;



      /// Начало первого текстового сообщения пользователя; null — сообщений с текстом ещё нет
  @JsonKey(
    
    name: r'subject',
    required: true,
    includeIfNull: true,
  )


  final String? subject;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminSupportTicket &&
      other.id == id &&
      other.status == status &&
      other.topic == topic &&
      other.sessionId == sessionId &&
      other.createdAt == createdAt &&
      other.closedAt == closedAt &&
      other.lastMessageAt == lastMessageAt &&
      other.rating == rating &&
      other.user == user &&
      other.subject == subject;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode +
        topic.hashCode +
        (sessionId == null ? 0 : sessionId.hashCode) +
        createdAt.hashCode +
        (closedAt == null ? 0 : closedAt.hashCode) +
        (lastMessageAt == null ? 0 : lastMessageAt.hashCode) +
        (rating == null ? 0 : rating.hashCode) +
        user.hashCode +
        (subject == null ? 0 : subject.hashCode);

  factory AdminSupportTicket.fromJson(Map<String, dynamic> json) => _$AdminSupportTicketFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSupportTicketToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum AdminSupportTicketStatusEnum {
@JsonValue(r'open')
open(r'open'),
@JsonValue(r'closed')
closed(r'closed');

const AdminSupportTicketStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


