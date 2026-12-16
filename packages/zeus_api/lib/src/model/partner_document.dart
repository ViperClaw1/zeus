//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'partner_document.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PartnerDocument {
  /// Returns a new [PartnerDocument] instance.
  PartnerDocument({

    required  this.id,

    required  this.title,

    required  this.sizeBytes,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'sizeBytes',
    required: true,
    includeIfNull: false,
  )


  final int sizeBytes;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PartnerDocument &&
      other.id == id &&
      other.title == title &&
      other.sizeBytes == sizeBytes &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        title.hashCode +
        sizeBytes.hashCode +
        createdAt.hashCode;

  factory PartnerDocument.fromJson(Map<String, dynamic> json) => _$PartnerDocumentFromJson(json);

  Map<String, dynamic> toJson() => _$PartnerDocumentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

