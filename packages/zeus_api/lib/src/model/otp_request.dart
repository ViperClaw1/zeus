//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'otp_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OtpRequest {
  /// Returns a new [OtpRequest] instance.
  OtpRequest({

    required  this.phone,

     this.language,
  });

      /// `+7` (Казахстан) и 10 цифр или `+996` (Кыргызстан) и 9 цифр
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



      /// Язык текста SMS — язык приложения; если не передан — `ru`.
  @JsonKey(
    
    name: r'language',
    required: false,
    includeIfNull: false,
  )


  final OtpRequestLanguageEnum? language;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OtpRequest &&
      other.phone == phone &&
      other.language == language;

    @override
    int get hashCode =>
        phone.hashCode +
        language.hashCode;

  factory OtpRequest.fromJson(Map<String, dynamic> json) => _$OtpRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OtpRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Язык текста SMS — язык приложения; если не передан — `ru`.
enum OtpRequestLanguageEnum {
@JsonValue(r'ru')
ru(r'ru'),
@JsonValue(r'kk')
kk(r'kk');

const OtpRequestLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}


