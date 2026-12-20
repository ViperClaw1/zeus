//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'camera.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Camera {
  /// Returns a new [Camera] instance.
  Camera({

    required  this.id,

    required  this.stationId,

    required  this.name,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'stationId',
    required: true,
    includeIfNull: false,
  )


  final String stationId;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Camera &&
      other.id == id &&
      other.stationId == stationId &&
      other.name == name;

    @override
    int get hashCode =>
        id.hashCode +
        stationId.hashCode +
        name.hashCode;

  factory Camera.fromJson(Map<String, dynamic> json) => _$CameraFromJson(json);

  Map<String, dynamic> toJson() => _$CameraToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

