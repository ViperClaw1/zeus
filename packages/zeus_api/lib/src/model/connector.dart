//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/connector_status.dart';
import 'package:zeus_api/src/model/connector_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Connector {
  /// Returns a new [Connector] instance.
  Connector({

    required  this.id,

     this.ocppConnectorId,

    required  this.type,

    required  this.powerKw,

     this.currentType,

    required  this.status,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'ocppConnectorId',
    required: false,
    includeIfNull: false,
  )


  final int? ocppConnectorId;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ConnectorType type;



  @JsonKey(
    
    name: r'powerKw',
    required: true,
    includeIfNull: false,
  )


  final num powerKw;



  @JsonKey(
    
    name: r'currentType',
    required: false,
    includeIfNull: false,
  )


  final ConnectorCurrentTypeEnum? currentType;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final ConnectorStatus status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Connector &&
      other.id == id &&
      other.ocppConnectorId == ocppConnectorId &&
      other.type == type &&
      other.powerKw == powerKw &&
      other.currentType == currentType &&
      other.status == status;

    @override
    int get hashCode =>
        id.hashCode +
        ocppConnectorId.hashCode +
        type.hashCode +
        powerKw.hashCode +
        currentType.hashCode +
        status.hashCode;

  factory Connector.fromJson(Map<String, dynamic> json) => _$ConnectorFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ConnectorCurrentTypeEnum {
@JsonValue(r'AC')
AC(r'AC'),
@JsonValue(r'DC')
DC(r'DC');

const ConnectorCurrentTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


