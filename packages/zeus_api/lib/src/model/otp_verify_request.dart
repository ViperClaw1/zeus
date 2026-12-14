//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'otp_verify_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OtpVerifyRequest {
  /// Returns a new [OtpVerifyRequest] instance.
  OtpVerifyRequest({

    required  this.phone,

    required  this.code,

     this.mode,
  });

      /// `+7` (Казахстан) и 10 цифр или `+996` (Кыргызстан) и 9 цифр
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



      /// Режим входа; если не передан — `client`. `client` — мобильное приложение: роль берётся из учётной записи. Номер, который админ привязал к партнёру, входит как `partner`; любой другой — как `client` (учётная запись создаётся при первом входе). `admin` — админка. 
  @JsonKey(
    
    name: r'mode',
    required: false,
    includeIfNull: false,
  )


  final OtpVerifyRequestModeEnum? mode;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OtpVerifyRequest &&
      other.phone == phone &&
      other.code == code &&
      other.mode == mode;

    @override
    int get hashCode =>
        phone.hashCode +
        code.hashCode +
        mode.hashCode;

  factory OtpVerifyRequest.fromJson(Map<String, dynamic> json) => _$OtpVerifyRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OtpVerifyRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Режим входа; если не передан — `client`. `client` — мобильное приложение: роль берётся из учётной записи. Номер, который админ привязал к партнёру, входит как `partner`; любой другой — как `client` (учётная запись создаётся при первом входе). `admin` — админка. 
enum OtpVerifyRequestModeEnum {
@JsonValue(r'client')
client(r'client'),
@JsonValue(r'admin')
admin(r'admin');

const OtpVerifyRequestModeEnum(this.value);

final String value;

@override
String toString() => value;
}


