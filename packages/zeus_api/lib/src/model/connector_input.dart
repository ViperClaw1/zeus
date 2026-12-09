//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/connector_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'connector_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConnectorInput {
  /// Returns a new [ConnectorInput] instance.
  ConnectorInput({

    required  this.ocppConnectorId,

    required  this.type,

    required  this.currentType,

    required  this.powerKw,
  });

          // minimum: 1
          // maximum: 32
  @JsonKey(
    
    name: r'ocppConnectorId',
    required: true,
    includeIfNull: false,
  )


  final int ocppConnectorId;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ConnectorType type;



  @JsonKey(
    
    name: r'currentType',
    required: true,
    includeIfNull: false,
  )


  final ConnectorInputCurrentTypeEnum currentType;



          // minimum: 0
          // maximum: 1000
  @JsonKey(
    
    name: r'powerKw',
    required: true,
    includeIfNull: false,
  )


  final num powerKw;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConnectorInput &&
      other.ocppConnectorId == ocppConnectorId &&
      other.type == type &&
      other.currentType == currentType &&
      other.powerKw == powerKw;

    @override
    int get hashCode =>
        ocppConnectorId.hashCode +
        type.hashCode +
        currentType.hashCode +
        powerKw.hashCode;

  factory ConnectorInput.fromJson(Map<String, dynamic> json) => _$ConnectorInputFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectorInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ConnectorInputCurrentTypeEnum {
@JsonValue(r'AC')
AC(r'AC'),
@JsonValue(r'DC')
DC(r'DC');

const ConnectorInputCurrentTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


