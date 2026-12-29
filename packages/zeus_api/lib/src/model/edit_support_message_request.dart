//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'edit_support_message_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EditSupportMessageRequest {
  /// Returns a new [EditSupportMessageRequest] instance.
  EditSupportMessageRequest({

    required  this.text,
  });

  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EditSupportMessageRequest &&
      other.text == text;

    @override
    int get hashCode =>
        text.hashCode;

  factory EditSupportMessageRequest.fromJson(Map<String, dynamic> json) => _$EditSupportMessageRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EditSupportMessageRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

