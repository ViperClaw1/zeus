//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// `accountant` — бухгалтер: входит в админку, видит и ведёт только финансы
enum Role {
  @JsonValue(r'client')
  client(r'client'),
  @JsonValue(r'partner')
  partner(r'partner'),
  @JsonValue(r'admin')
  admin(r'admin'),
  @JsonValue(r'accountant')
  accountant(r'accountant');

  const Role(this.value);

  final String value;

  @override
  String toString() => value;
}
