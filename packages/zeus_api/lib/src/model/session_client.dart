//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_client.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionClient {
  /// Returns a new [SessionClient] instance.
  SessionClient({

    required  this.id,

    required  this.phone,

    required  this.name,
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



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionClient &&
      other.id == id &&
      other.phone == phone &&
      other.name == name;

    @override
    int get hashCode =>
        id.hashCode +
        phone.hashCode +
        (name == null ? 0 : name.hashCode);

  factory SessionClient.fromJson(Map<String, dynamic> json) => _$SessionClientFromJson(json);

  Map<String, dynamic> toJson() => _$SessionClientToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

