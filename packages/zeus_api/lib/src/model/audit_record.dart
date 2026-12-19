//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/audit_actor.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_record.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuditRecord {
  /// Returns a new [AuditRecord] instance.
  AuditRecord({

    required  this.id,

    required  this.createdAt,

    required  this.action,

    required  this.actorId,

    required  this.actor,

    required  this.entityId,

    required  this.entityName,

    required  this.before,

    required  this.after,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



      /// Например `station.update`, `station.reset`, `connector.unlock`, `opex.add`, `month.close`, `payout.record`, `partner.profile`, `document.add`, `user.create`. Список пополняется: неизвестное действие показывать как есть
  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  )


  final String action;



  @JsonKey(
    
    name: r'actorId',
    required: true,
    includeIfNull: false,
  )


  final String actorId;



      /// Кто сделал; null — аккаунт удалён
  @JsonKey(
    
    name: r'actor',
    required: true,
    includeIfNull: true,
  )


  final AuditActor? actor;



      /// Что изменено: id станции, коннектора или пользователя
  @JsonKey(
    
    name: r'entityId',
    required: true,
    includeIfNull: false,
  )


  final String entityId;



      /// «ZEUS #24», имя или телефон пользователя — на сегодня; null — объект удалён
  @JsonKey(
    
    name: r'entityName',
    required: true,
    includeIfNull: true,
  )


  final String? entityName;



      /// Поля до изменения, набор зависит от действия; деньги в тиынах
  @JsonKey(
    
    name: r'before',
    required: true,
    includeIfNull: true,
  )


  final Map<String, Object?>? before;



      /// Поля после изменения или ответ станции на команду
  @JsonKey(
    
    name: r'after',
    required: true,
    includeIfNull: true,
  )


  final Map<String, Object?>? after;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AuditRecord &&
      other.id == id &&
      other.createdAt == createdAt &&
      other.action == action &&
      other.actorId == actorId &&
      other.actor == actor &&
      other.entityId == entityId &&
      other.entityName == entityName &&
      other.before == before &&
      other.after == after;

    @override
    int get hashCode =>
        id.hashCode +
        createdAt.hashCode +
        action.hashCode +
        actorId.hashCode +
        (actor == null ? 0 : actor.hashCode) +
        entityId.hashCode +
        (entityName == null ? 0 : entityName.hashCode) +
        (before == null ? 0 : before.hashCode) +
        (after == null ? 0 : after.hashCode);

  factory AuditRecord.fromJson(Map<String, dynamic> json) => _$AuditRecordFromJson(json);

  Map<String, dynamic> toJson() => _$AuditRecordToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

