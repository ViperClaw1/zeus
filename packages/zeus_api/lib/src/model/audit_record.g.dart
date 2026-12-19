// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_record.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditRecordCWProxy {
  AuditRecord id(String id);

  AuditRecord createdAt(DateTime createdAt);

  AuditRecord action(String action);

  AuditRecord actorId(String actorId);

  AuditRecord actor(AuditActor? actor);

  AuditRecord entityId(String entityId);

  AuditRecord entityName(String? entityName);

  AuditRecord before(Map<String, Object?>? before);

  AuditRecord after(Map<String, Object?>? after);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditRecord(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditRecord(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditRecord call({
    String id,
    DateTime createdAt,
    String action,
    String actorId,
    AuditActor? actor,
    String entityId,
    String? entityName,
    Map<String, Object?>? before,
    Map<String, Object?>? after,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditRecord.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditRecord.copyWith.fieldName(...)`
class _$AuditRecordCWProxyImpl implements _$AuditRecordCWProxy {
  const _$AuditRecordCWProxyImpl(this._value);

  final AuditRecord _value;

  @override
  AuditRecord id(String id) => this(id: id);

  @override
  AuditRecord createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  AuditRecord action(String action) => this(action: action);

  @override
  AuditRecord actorId(String actorId) => this(actorId: actorId);

  @override
  AuditRecord actor(AuditActor? actor) => this(actor: actor);

  @override
  AuditRecord entityId(String entityId) => this(entityId: entityId);

  @override
  AuditRecord entityName(String? entityName) => this(entityName: entityName);

  @override
  AuditRecord before(Map<String, Object?>? before) => this(before: before);

  @override
  AuditRecord after(Map<String, Object?>? after) => this(after: after);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditRecord(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditRecord(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditRecord call({
    Object? id = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? action = const $CopyWithPlaceholder(),
    Object? actorId = const $CopyWithPlaceholder(),
    Object? actor = const $CopyWithPlaceholder(),
    Object? entityId = const $CopyWithPlaceholder(),
    Object? entityName = const $CopyWithPlaceholder(),
    Object? before = const $CopyWithPlaceholder(),
    Object? after = const $CopyWithPlaceholder(),
  }) {
    return AuditRecord(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      action: action == const $CopyWithPlaceholder()
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as String,
      actorId: actorId == const $CopyWithPlaceholder()
          ? _value.actorId
          // ignore: cast_nullable_to_non_nullable
          : actorId as String,
      actor: actor == const $CopyWithPlaceholder()
          ? _value.actor
          // ignore: cast_nullable_to_non_nullable
          : actor as AuditActor?,
      entityId: entityId == const $CopyWithPlaceholder()
          ? _value.entityId
          // ignore: cast_nullable_to_non_nullable
          : entityId as String,
      entityName: entityName == const $CopyWithPlaceholder()
          ? _value.entityName
          // ignore: cast_nullable_to_non_nullable
          : entityName as String?,
      before: before == const $CopyWithPlaceholder()
          ? _value.before
          // ignore: cast_nullable_to_non_nullable
          : before as Map<String, Object?>?,
      after: after == const $CopyWithPlaceholder()
          ? _value.after
          // ignore: cast_nullable_to_non_nullable
          : after as Map<String, Object?>?,
    );
  }
}

extension $AuditRecordCopyWith on AuditRecord {
  /// Returns a callable class that can be used as follows: `instanceOfAuditRecord.copyWith(...)` or like so:`instanceOfAuditRecord.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditRecordCWProxy get copyWith => _$AuditRecordCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditRecord _$AuditRecordFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditRecord', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'createdAt',
          'action',
          'actorId',
          'actor',
          'entityId',
          'entityName',
          'before',
          'after',
        ],
      );
      final val = AuditRecord(
        id: $checkedConvert('id', (v) => v as String),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        action: $checkedConvert('action', (v) => v as String),
        actorId: $checkedConvert('actorId', (v) => v as String),
        actor: $checkedConvert(
          'actor',
          (v) =>
              v == null ? null : AuditActor.fromJson(v as Map<String, dynamic>),
        ),
        entityId: $checkedConvert('entityId', (v) => v as String),
        entityName: $checkedConvert('entityName', (v) => v as String?),
        before: $checkedConvert('before', (v) => v as Map<String, dynamic>?),
        after: $checkedConvert('after', (v) => v as Map<String, dynamic>?),
      );
      return val;
    });

Map<String, dynamic> _$AuditRecordToJson(AuditRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt.toIso8601String(),
      'action': instance.action,
      'actorId': instance.actorId,
      'actor': instance.actor?.toJson(),
      'entityId': instance.entityId,
      'entityName': instance.entityName,
      'before': instance.before,
      'after': instance.after,
    };
