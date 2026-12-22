//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_support_ticket_all_of_user.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSupportTicketAllOfUser {
  /// Returns a new [AdminSupportTicketAllOfUser] instance.
  AdminSupportTicketAllOfUser({

    required  this.id,

    required  this.phone,

    required  this.name,

    required  this.role,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// `+7` (Казахстан) и 10 цифр или `+996` (Кыргызстан) и 9 цифр
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



      /// Имя или название компании; null — показывать телефон
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  )


  final Role role;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminSupportTicketAllOfUser &&
      other.id == id &&
      other.phone == phone &&
      other.name == name &&
      other.role == role;

    @override
    int get hashCode =>
        id.hashCode +
        phone.hashCode +
        (name == null ? 0 : name.hashCode) +
        role.hashCode;

  factory AdminSupportTicketAllOfUser.fromJson(Map<String, dynamic> json) => _$AdminSupportTicketAllOfUserFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSupportTicketAllOfUserToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

