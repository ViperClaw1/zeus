//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum Role {
  @JsonValue(r'client')
  client(r'client'),
  @JsonValue(r'partner')
  partner(r'partner'),
  @JsonValue(r'admin')
  admin(r'admin');

  const Role(this.value);

  final String value;

  @override
  String toString() => value;
}
