//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum ConnectorStatus {
  @JsonValue(r'available')
  available(r'available'),
  @JsonValue(r'occupied')
  occupied(r'occupied'),
  @JsonValue(r'charging')
  charging(r'charging'),
  @JsonValue(r'faulted')
  faulted(r'faulted'),
  @JsonValue(r'unavailable')
  unavailable(r'unavailable'),
  @JsonValue(r'offline')
  offline(r'offline');

  const ConnectorStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
