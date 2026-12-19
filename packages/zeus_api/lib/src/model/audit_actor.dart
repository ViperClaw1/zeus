//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_actor.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditActor {
  /// Returns a new [AuditActor] instance.
  AuditActor({

    required  this.phone,

    required  this.name,

    required  this.role,
  });

      /// `+7` (Казахстан) и 10 цифр или `+996` (Кыргызстан) и 9 цифр
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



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
    bool operator ==(Object other) => identical(this, other) || other is AuditActor &&
      other.phone == phone &&
      other.name == name &&
      other.role == role;

    @override
    int get hashCode =>
        phone.hashCode +
        (name == null ? 0 : name.hashCode) +
        role.hashCode;

  factory AuditActor.fromJson(Map<String, dynamic> json) => _$AuditActorFromJson(json);

  Map<String, dynamic> toJson() => _$AuditActorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

