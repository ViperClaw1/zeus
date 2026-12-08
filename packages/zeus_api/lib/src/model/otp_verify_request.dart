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



      /// Режим входа; если не передан — `client`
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

/// Режим входа; если не передан — `client`
enum OtpVerifyRequestModeEnum {
@JsonValue(r'client')
client(r'client'),
@JsonValue(r'partner')
partner(r'partner'),
@JsonValue(r'admin')
admin(r'admin');

const OtpVerifyRequestModeEnum(this.value);

final String value;

@override
String toString() => value;
}


