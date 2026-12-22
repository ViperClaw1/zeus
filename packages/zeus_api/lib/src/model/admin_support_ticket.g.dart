// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_support_ticket.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSupportTicketCWProxy {
  AdminSupportTicket id(String id);

  AdminSupportTicket status(AdminSupportTicketStatusEnum status);

  AdminSupportTicket topic(SupportTopic topic);

  AdminSupportTicket sessionId(String? sessionId);

  AdminSupportTicket createdAt(DateTime createdAt);

  AdminSupportTicket closedAt(DateTime? closedAt);

  AdminSupportTicket lastMessageAt(DateTime? lastMessageAt);

  AdminSupportTicket rating(int? rating);

  AdminSupportTicket user(AdminSupportTicketAllOfUser user);

  AdminSupportTicket subject(String? subject);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSupportTicket(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSupportTicket(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSupportTicket call({
    String id,
    AdminSupportTicketStatusEnum status,
    SupportTopic topic,
    String? sessionId,
    DateTime createdAt,
    DateTime? closedAt,
    DateTime? lastMessageAt,
    int? rating,
    AdminSupportTicketAllOfUser user,
    String? subject,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAdminSupportTicket.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAdminSupportTicket.copyWith.fieldName(...)`
class _$AdminSupportTicketCWProxyImpl implements _$AdminSupportTicketCWProxy {
  const _$AdminSupportTicketCWProxyImpl(this._value);

  final AdminSupportTicket _value;

  @override
  AdminSupportTicket id(String id) => this(id: id);

  @override
  AdminSupportTicket status(AdminSupportTicketStatusEnum status) =>
      this(status: status);

  @override
  AdminSupportTicket topic(SupportTopic topic) => this(topic: topic);

  @override
  AdminSupportTicket sessionId(String? sessionId) => this(sessionId: sessionId);

  @override
  AdminSupportTicket createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  AdminSupportTicket closedAt(DateTime? closedAt) => this(closedAt: closedAt);

  @override
  AdminSupportTicket lastMessageAt(DateTime? lastMessageAt) =>
      this(lastMessageAt: lastMessageAt);

  @override
  AdminSupportTicket rating(int? rating) => this(rating: rating);

  @override
  AdminSupportTicket user(AdminSupportTicketAllOfUser user) => this(user: user);

  @override
  AdminSupportTicket subject(String? subject) => this(subject: subject);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AdminSupportTicket(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AdminSupportTicket(...).copyWith(id: 12, name: "My name")
  /// ````
  AdminSupportTicket call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? topic = const $CopyWithPlaceholder(),
    Object? sessionId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? closedAt = const $CopyWithPlaceholder(),
    Object? lastMessageAt = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? user = const $CopyWithPlaceholder(),
    Object? subject = const $CopyWithPlaceholder(),
  }) {
    return AdminSupportTicket(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminSupportTicketStatusEnum,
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
      user: user == const $CopyWithPlaceholder()
          ? _value.user
          // ignore: cast_nullable_to_non_nullable
          : user as AdminSupportTicketAllOfUser,
      subject: subject == const $CopyWithPlaceholder()
          ? _value.subject
          // ignore: cast_nullable_to_non_nullable
          : subject as String?,
    );
  }
}

extension $AdminSupportTicketCopyWith on AdminSupportTicket {
  /// Returns a callable class that can be used as follows: `instanceOfAdminSupportTicket.copyWith(...)` or like so:`instanceOfAdminSupportTicket.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSupportTicketCWProxy get copyWith =>
      _$AdminSupportTicketCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSupportTicket _$AdminSupportTicketFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminSupportTicket', json, ($checkedConvert) {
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
          'user',
          'subject',
        ],
      );
      final val = AdminSupportTicket(
        id: $checkedConvert('id', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$AdminSupportTicketStatusEnumEnumMap, v),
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
        user: $checkedConvert(
          'user',
          (v) =>
              AdminSupportTicketAllOfUser.fromJson(v as Map<String, dynamic>),
        ),
        subject: $checkedConvert('subject', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminSupportTicketToJson(AdminSupportTicket instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$AdminSupportTicketStatusEnumEnumMap[instance.status]!,
      'topic': _$SupportTopicEnumMap[instance.topic]!,
      'sessionId': ?instance.sessionId,
      'createdAt': instance.createdAt.toIso8601String(),
      'closedAt': instance.closedAt?.toIso8601String(),
      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
      'rating': instance.rating,
      'user': instance.user.toJson(),
      'subject': instance.subject,
    };

const _$AdminSupportTicketStatusEnumEnumMap = {
  AdminSupportTicketStatusEnum.open: 'open',
  AdminSupportTicketStatusEnum.closed: 'closed',
};

const _$SupportTopicEnumMap = {
  SupportTopic.charging: 'charging',
  SupportTopic.payment: 'payment',
  SupportTopic.other: 'other',
};
