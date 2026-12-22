// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_ticket.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SupportTicketCWProxy {
  SupportTicket id(String id);

  SupportTicket status(SupportTicketStatusEnum status);

  SupportTicket topic(SupportTopic topic);

  SupportTicket sessionId(String? sessionId);

  SupportTicket createdAt(DateTime createdAt);

  SupportTicket closedAt(DateTime? closedAt);

  SupportTicket lastMessageAt(DateTime? lastMessageAt);

  SupportTicket rating(int? rating);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SupportTicket(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SupportTicket(...).copyWith(id: 12, name: "My name")
  /// ````
  SupportTicket call({
    String id,
    SupportTicketStatusEnum status,
    SupportTopic topic,
    String? sessionId,
    DateTime createdAt,
    DateTime? closedAt,
    DateTime? lastMessageAt,
    int? rating,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSupportTicket.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSupportTicket.copyWith.fieldName(...)`
class _$SupportTicketCWProxyImpl implements _$SupportTicketCWProxy {
  const _$SupportTicketCWProxyImpl(this._value);

  final SupportTicket _value;

  @override
  SupportTicket id(String id) => this(id: id);

  @override
  SupportTicket status(SupportTicketStatusEnum status) => this(status: status);

  @override
  SupportTicket topic(SupportTopic topic) => this(topic: topic);

  @override
  SupportTicket sessionId(String? sessionId) => this(sessionId: sessionId);

  @override
  SupportTicket createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  SupportTicket closedAt(DateTime? closedAt) => this(closedAt: closedAt);

  @override
  SupportTicket lastMessageAt(DateTime? lastMessageAt) =>
      this(lastMessageAt: lastMessageAt);

  @override
  SupportTicket rating(int? rating) => this(rating: rating);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SupportTicket(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SupportTicket(...).copyWith(id: 12, name: "My name")
  /// ````
  SupportTicket call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? topic = const $CopyWithPlaceholder(),
    Object? sessionId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? closedAt = const $CopyWithPlaceholder(),
    Object? lastMessageAt = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
  }) {
    return SupportTicket(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SupportTicketStatusEnum,
      topic: topic == const $CopyWithPlaceholder()
          ? _value.topic
          // ignore: cast_nullable_to_non_nullable
          : topic as SupportTopic,
      sessionId: sessionId == const $CopyWithPlaceholder()
          ? _value.sessionId
          // ignore: cast_nullable_to_non_nullable
          : sessionId as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      closedAt: closedAt == const $CopyWithPlaceholder()
          ? _value.closedAt
          // ignore: cast_nullable_to_non_nullable
          : closedAt as DateTime?,
      lastMessageAt: lastMessageAt == const $CopyWithPlaceholder()
          ? _value.lastMessageAt
          // ignore: cast_nullable_to_non_nullable
          : lastMessageAt as DateTime?,
      rating: rating == const $CopyWithPlaceholder()
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as int?,
    );
  }
}

extension $SupportTicketCopyWith on SupportTicket {
  /// Returns a callable class that can be used as follows: `instanceOfSupportTicket.copyWith(...)` or like so:`instanceOfSupportTicket.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SupportTicketCWProxy get copyWith => _$SupportTicketCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportTicket _$SupportTicketFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SupportTicket', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'status',
          'topic',
          'createdAt',
          'closedAt',
          'lastMessageAt',
          'rating',
        ],
      );
      final val = SupportTicket(
        id: $checkedConvert('id', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$SupportTicketStatusEnumEnumMap, v),
        ),
        topic: $checkedConvert(
          'topic',
          (v) => $enumDecode(_$SupportTopicEnumMap, v),
        ),
        sessionId: $checkedConvert('sessionId', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        closedAt: $checkedConvert(
          'closedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        lastMessageAt: $checkedConvert(
          'lastMessageAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        rating: $checkedConvert('rating', (v) => (v as num?)?.toInt()),
      );
      return val;
    });

Map<String, dynamic> _$SupportTicketToJson(SupportTicket instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$SupportTicketStatusEnumEnumMap[instance.status]!,
      'topic': _$SupportTopicEnumMap[instance.topic]!,
      'sessionId': ?instance.sessionId,
      'createdAt': instance.createdAt.toIso8601String(),
      'closedAt': instance.closedAt?.toIso8601String(),
      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
      'rating': instance.rating,
    };

const _$SupportTicketStatusEnumEnumMap = {
  SupportTicketStatusEnum.open: 'open',
  SupportTicketStatusEnum.closed: 'closed',
};

const _$SupportTopicEnumMap = {
  SupportTopic.charging: 'charging',
  SupportTopic.payment: 'payment',
  SupportTopic.other: 'other',
};
