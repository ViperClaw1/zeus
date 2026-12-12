//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'command_outcome.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CommandOutcome {
  /// Returns a new [CommandOutcome] instance.
  CommandOutcome({

    required  this.status,

     this.reason,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final CommandOutcomeStatusEnum status;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CommandOutcome &&
      other.status == status &&
      other.reason == reason;

    @override
    int get hashCode =>
        status.hashCode +
        reason.hashCode;

  factory CommandOutcome.fromJson(Map<String, dynamic> json) => _$CommandOutcomeFromJson(json);

  Map<String, dynamic> toJson() => _$CommandOutcomeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CommandOutcomeStatusEnum {
@JsonValue(r'accepted')
accepted(r'accepted'),
@JsonValue(r'rejected')
rejected(r'rejected'),
@JsonValue(r'failed')
failed(r'failed');

const CommandOutcomeStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


