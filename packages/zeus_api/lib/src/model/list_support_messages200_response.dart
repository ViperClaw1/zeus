//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/support_message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'list_support_messages200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ListSupportMessages200Response {
  /// Returns a new [ListSupportMessages200Response] instance.
  ListSupportMessages200Response({

    required  this.items,

    required  this.nextCursor,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<SupportMessage> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ListSupportMessages200Response &&
      other.items == items &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory ListSupportMessages200Response.fromJson(Map<String, dynamic> json) => _$ListSupportMessages200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ListSupportMessages200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

