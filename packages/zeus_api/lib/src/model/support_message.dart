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

     this.photoUrl,

    required  this.createdAt,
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



      /// Подписанная ссылка на 1 час; истекла — перечитать переписку
  @JsonKey(
    
    name: r'photoUrl',
    required: false,
    includeIfNull: false,
  )


  final String? photoUrl;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SupportMessage &&
      other.id == id &&
      other.clientId == clientId &&
      other.author == author &&
      other.text == text &&
      other.photoUrl == photoUrl &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        (clientId == null ? 0 : clientId.hashCode) +
        author.hashCode +
        (text == null ? 0 : text.hashCode) +
        (photoUrl == null ? 0 : photoUrl.hashCode) +
        createdAt.hashCode;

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


