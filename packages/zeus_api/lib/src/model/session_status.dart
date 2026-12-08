//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum SessionStatus {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'authorized')
  authorized(r'authorized'),
  @JsonValue(r'charging')
  charging(r'charging'),
  @JsonValue(r'stopping')
  stopping(r'stopping'),
  @JsonValue(r'completed')
  completed(r'completed'),
  @JsonValue(r'failed')
  failed(r'failed');

  const SessionStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
