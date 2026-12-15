//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_station_all_of_active_sessions.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminStationAllOfActiveSessions {
  /// Returns a new [AdminStationAllOfActiveSessions] instance.
  AdminStationAllOfActiveSessions({

    required  this.id,

    required  this.connectorId,

    required  this.startedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'connectorId',
    required: true,
    includeIfNull: false,
  )


  final String connectorId;



  @JsonKey(
    
    name: r'startedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminStationAllOfActiveSessions &&
      other.id == id &&
      other.connectorId == connectorId &&
      other.startedAt == startedAt;

    @override
    int get hashCode =>
        id.hashCode +
        connectorId.hashCode +
        startedAt.hashCode;

  factory AdminStationAllOfActiveSessions.fromJson(Map<String, dynamic> json) => _$AdminStationAllOfActiveSessionsFromJson(json);

  Map<String, dynamic> toJson() => _$AdminStationAllOfActiveSessionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

