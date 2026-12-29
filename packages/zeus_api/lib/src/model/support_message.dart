//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'support_message.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SupportMessage {
  /// Returns a new [SupportMessage] instance.
  SupportMessage({

    required  this.id,

     this.clientId,

    required  this.author,

     this.text,

    required  this.hasPhoto,

    required  this.createdAt,

     this.editedAt,

     this.deletedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Из запроса — по нему приложение сводит оптимистичное сообщение с пришедшим
  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;



      /// `system` — «Диалог завершён» и подобные; текст по `text`
  @JsonKey(
    
    name: r'author',
    required: true,
    includeIfNull: false,
  )


  final SupportMessageAuthorEnum author;



  @JsonKey(
    
    name: r'text',
    required: false,
    includeIfNull: false,
  )


  final String? text;



      /// Фото — `GET /support/tickets/{ticketId}/messages/{messageId}/photo`
  @JsonKey(
    
    name: r'hasPhoto',
    required: true,
    includeIfNull: false,
  )


  final bool hasPhoto;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



      /// Когда автор последний раз изменил текст
  @JsonKey(
    
    name: r'editedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? editedAt;



      /// Удалено автором: `text` null, `hasPhoto` false — «Сообщение удалено»
  @JsonKey(
    
    name: r'deletedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? deletedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SupportMessage &&
      other.id == id &&
      other.clientId == clientId &&
      other.author == author &&
      other.text == text &&
      other.hasPhoto == hasPhoto &&
      other.createdAt == createdAt &&
      other.editedAt == editedAt &&
      other.deletedAt == deletedAt;

    @override
    int get hashCode =>
        id.hashCode +
        (clientId == null ? 0 : clientId.hashCode) +
        author.hashCode +
        (text == null ? 0 : text.hashCode) +
        hasPhoto.hashCode +
        createdAt.hashCode +
        (editedAt == null ? 0 : editedAt.hashCode) +
        (deletedAt == null ? 0 : deletedAt.hashCode);

  factory SupportMessage.fromJson(Map<String, dynamic> json) => _$SupportMessageFromJson(json);

  Map<String, dynamic> toJson() => _$SupportMessageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// `system` — «Диалог завершён» и подобные; текст по `text`
enum SupportMessageAuthorEnum {
@JsonValue(r'user')
user(r'user'),
@JsonValue(r'operator')
operator_(r'operator'),
@JsonValue(r'system')
system(r'system');

const SupportMessageAuthorEnum(this.value);

final String value;

@override
String toString() => value;
}


