//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_user_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminUserUpdate {
  /// Returns a new [AdminUserUpdate] instance.
  AdminUserUpdate({

    required  this.name,

    required  this.blocked,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'blocked',
    required: true,
    includeIfNull: false,
  )


  final bool blocked;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminUserUpdate &&
      other.name == name &&
      other.blocked == blocked;

    @override
    int get hashCode =>
        (name == null ? 0 : name.hashCode) +
        blocked.hashCode;

  factory AdminUserUpdate.fromJson(Map<String, dynamic> json) => _$AdminUserUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUserUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

