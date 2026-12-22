//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// «Не начинается зарядка», «Оплата и возврат», «Другой вопрос» (и текст без выбора темы)
enum SupportTopic {
  @JsonValue(r'charging')
  charging(r'charging'),
  @JsonValue(r'payment')
  payment(r'payment'),
  @JsonValue(r'other')
  other(r'other');

  const SupportTopic(this.value);

  final String value;

  @override
  String toString() => value;
}
