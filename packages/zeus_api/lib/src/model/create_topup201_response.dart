//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_topup201_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateTopup201Response {
  /// Returns a new [CreateTopup201Response] instance.
  CreateTopup201Response({

    required  this.topupId,

    required  this.status,

     this.redirectUrl,
  });

  @JsonKey(
    
    name: r'topupId',
    required: true,
    includeIfNull: false,
  )


  final String topupId;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final CreateTopup201ResponseStatusEnum status;



  @JsonKey(
    
    name: r'redirectUrl',
    required: false,
    includeIfNull: false,
  )


  final String? redirectUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateTopup201Response &&
      other.topupId == topupId &&
      other.status == status &&
      other.redirectUrl == redirectUrl;

    @override
    int get hashCode =>
        topupId.hashCode +
        status.hashCode +
        redirectUrl.hashCode;

  factory CreateTopup201Response.fromJson(Map<String, dynamic> json) => _$CreateTopup201ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTopup201ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreateTopup201ResponseStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'succeeded')
succeeded(r'succeeded'),
@JsonValue(r'failed')
failed(r'failed');

const CreateTopup201ResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


