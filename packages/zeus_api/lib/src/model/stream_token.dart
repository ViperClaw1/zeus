//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stream_token.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StreamToken {
  /// Returns a new [StreamToken] instance.
  StreamToken({

    required  this.token,

    required  this.expiresAt,
  });

  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;



  @JsonKey(
    
    name: r'expiresAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime expiresAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StreamToken &&
      other.token == token &&
      other.expiresAt == expiresAt;

    @override
    int get hashCode =>
        token.hashCode +
        expiresAt.hashCode;

  factory StreamToken.fromJson(Map<String, dynamic> json) => _$StreamTokenFromJson(json);

  Map<String, dynamic> toJson() => _$StreamTokenToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

