//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_tokens.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthTokens {
  /// Returns a new [AuthTokens] instance.
  AuthTokens({

    required  this.accessToken,

    required  this.refreshToken,

    required  this.role,
  });

      /// JWT, живёт 15 мин
  @JsonKey(
    
    name: r'accessToken',
    required: true,
    includeIfNull: false,
  )


  final String accessToken;



      /// Живёт 30 дней, одноразовый (ротация). `null` для `mode: admin` — токен в httpOnly cookie `zeus_rt` (ADR-0015)
  @JsonKey(
    
    name: r'refreshToken',
    required: true,
    includeIfNull: true,
  )


  final String? refreshToken;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  )


  final Role role;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AuthTokens &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken &&
      other.role == role;

    @override
    int get hashCode =>
        accessToken.hashCode +
        (refreshToken == null ? 0 : refreshToken.hashCode) +
        role.hashCode;

  factory AuthTokens.fromJson(Map<String, dynamic> json) => _$AuthTokensFromJson(json);

  Map<String, dynamic> toJson() => _$AuthTokensToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

