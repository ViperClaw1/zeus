//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_user_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminUserInput {
  /// Returns a new [AdminUserInput] instance.
  AdminUserInput({

    required  this.phone,

    required  this.role,

     this.name,
  });

      /// `+7` (Казахстан) и 10 цифр или `+996` (Кыргызстан) и 9 цифр
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  )


  final Role role;



  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminUserInput &&
      other.phone == phone &&
      other.role == role &&
      other.name == name;

    @override
    int get hashCode =>
        phone.hashCode +
        role.hashCode +
        (name == null ? 0 : name.hashCode);

  factory AdminUserInput.fromJson(Map<String, dynamic> json) => _$AdminUserInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUserInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

