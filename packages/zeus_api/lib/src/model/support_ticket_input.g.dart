// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_ticket_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SupportTicketInputCWProxy {
  SupportTicketInput topic(SupportTopic? topic);

  SupportTicketInput sessionId(String? sessionId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SupportTicketInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SupportTicketInput(...).copyWith(id: 12, name: "My name")
  /// ````
  SupportTicketInput call({SupportTopic? topic, String? sessionId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSupportTicketInput.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSupportTicketInput.copyWith.fieldName(...)`
class _$SupportTicketInputCWProxyImpl implements _$SupportTicketInputCWProxy {
  const _$SupportTicketInputCWProxyImpl(this._value);

  final SupportTicketInput _value;

  @override
  SupportTicketInput topic(SupportTopic? topic) => this(topic: topic);

  @override
  SupportTicketInput sessionId(String? sessionId) => this(sessionId: sessionId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SupportTicketInput(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SupportTicketInput(...).copyWith(id: 12, name: "My name")
  /// ````
  SupportTicketInput call({
    Object? topic = const $CopyWithPlaceholder(),
    Object? sessionId = const $CopyWithPlaceholder(),
  }) {
    return SupportTicketInput(
      topic: topic == const $CopyWithPlaceholder()
          ? _value.topic
          // ignore: cast_nullable_to_non_nullable
          : topic as SupportTopic?,
      sessionId: sessionId == const $CopyWithPlaceholder()
          ? _value.sessionId
          // ignore: cast_nullable_to_non_nullable
          : sessionId as String?,
    );
  }
}

extension $SupportTicketInputCopyWith on SupportTicketInput {
  /// Returns a callable class that can be used as follows: `instanceOfSupportTicketInput.copyWith(...)` or like so:`instanceOfSupportTicketInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SupportTicketInputCWProxy get copyWith =>
      _$SupportTicketInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportTicketInput _$SupportTicketInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SupportTicketInput', json, ($checkedConvert) {
      final val = SupportTicketInput(
        topic: $checkedConvert(
          'topic',
          (v) => $enumDecodeNullable(_$SupportTopicEnumMap, v),
        ),
        sessionId: $checkedConvert('sessionId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SupportTicketInputToJson(SupportTicketInput instance) =>
    <String, dynamic>{
      'topic': ?_$SupportTopicEnumMap[instance.topic],
      'sessionId': ?instance.sessionId,
    };

const _$SupportTopicEnumMap = {
  SupportTopic.charging: 'charging',
  SupportTopic.payment: 'payment',
  SupportTopic.other: 'other',
};
