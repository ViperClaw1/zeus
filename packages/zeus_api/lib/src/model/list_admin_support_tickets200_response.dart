//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/admin_support_ticket.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'list_admin_support_tickets200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ListAdminSupportTickets200Response {
  /// Returns a new [ListAdminSupportTickets200Response] instance.
  ListAdminSupportTickets200Response({

    required  this.items,

    required  this.nextCursor,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<AdminSupportTicket> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ListAdminSupportTickets200Response &&
      other.items == items &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory ListAdminSupportTickets200Response.fromJson(Map<String, dynamic> json) => _$ListAdminSupportTickets200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ListAdminSupportTickets200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

