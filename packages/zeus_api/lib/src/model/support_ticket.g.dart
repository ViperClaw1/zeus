// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_ticket.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SupportTicketCWProxy {
  SupportTicket id(String id);

  SupportTicket status(SupportTicketStatusEnum status);

  SupportTicket createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SupportTicket(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SupportTicket(...).copyWith(id: 12, name: "My name")
  /// ````
  SupportTicket call({
    String id,
    SupportTicketStatusEnum status,
    DateTime createdAt,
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
  SupportTicket createdAt(DateTime createdAt) => this(createdAt: createdAt);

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
    Object? createdAt = const $CopyWithPlaceholder(),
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
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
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
      $checkKeys(json, requiredKeys: const ['id', 'status', 'createdAt']);
      final val = SupportTicket(
        id: $checkedConvert('id', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$SupportTicketStatusEnumEnumMap, v),
        ),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SupportTicketToJson(SupportTicket instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$SupportTicketStatusEnumEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$SupportTicketStatusEnumEnumMap = {
  SupportTicketStatusEnum.open: 'open',
  SupportTicketStatusEnum.waiting: 'waiting',
  SupportTicketStatusEnum.closed: 'closed',
};
