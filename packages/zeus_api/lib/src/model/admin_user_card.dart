//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:zeus_api/src/model/charging_session.dart';
import 'package:zeus_api/src/model/role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_user_card.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminUserCard {
  /// Returns a new [AdminUserCard] instance.
  AdminUserCard({

    required  this.id,

    required  this.phone,

    required  this.name,

    required  this.role,

    required  this.balance,

    required  this.sessions,

    required  this.createdAt,

    required  this.blocked,

    required  this.charging,

    required  this.energyWh,

    required  this.spent,

    required  this.activeSession,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// `+7` (Казахстан) и 10 цифр или `+996` (Кыргызстан) и 9 цифр
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



      /// Имя или название компании; null — показывать телефон
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  )


  final Role role;



      /// Клиент — кошелёк (без холда идущей зарядки), партнёр — «к выплате»; у admin и accountant — 0
          // minimum: 0
  @JsonKey(
    
    name: r'balance',
    required: true,
    includeIfNull: false,
  )


  final int balance;



      /// Завершённые зарядки клиента; у других ролей 0
  @JsonKey(
    
    name: r'sessions',
    required: true,
    includeIfNull: false,
  )


  final int sessions;



      /// Регистрация
  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'blocked',
    required: true,
    includeIfNull: false,
  )


  final bool blocked;



      /// Идёт зарядка — статус «Заряжает»
  @JsonKey(
    
    name: r'charging',
    required: true,
    includeIfNull: false,
  )


  final bool charging;



      /// Потреблено за всё время
  @JsonKey(
    
    name: r'energyWh',
    required: true,
    includeIfNull: false,
  )


  final int energyWh;



      /// Списано за зарядки за всё время
          // minimum: 0
  @JsonKey(
    
    name: r'spent',
    required: true,
    includeIfNull: false,
  )


  final int spent;



      /// Идущая зарядка — плашка «Заряжается сейчас»
  @JsonKey(
    
    name: r'activeSession',
    required: true,
    includeIfNull: true,
  )


  final ChargingSession? activeSession;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminUserCard &&
      other.id == id &&
      other.phone == phone &&
      other.name == name &&
      other.role == role &&
      other.balance == balance &&
      other.sessions == sessions &&
      other.createdAt == createdAt &&
      other.blocked == blocked &&
      other.charging == charging &&
      other.energyWh == energyWh &&
      other.spent == spent &&
      other.activeSession == activeSession;

    @override
    int get hashCode =>
        id.hashCode +
        phone.hashCode +
        (name == null ? 0 : name.hashCode) +
        role.hashCode +
        balance.hashCode +
        sessions.hashCode +
        createdAt.hashCode +
        blocked.hashCode +
        charging.hashCode +
        energyWh.hashCode +
        spent.hashCode +
        (activeSession == null ? 0 : activeSession.hashCode);

  factory AdminUserCard.fromJson(Map<String, dynamic> json) => _$AdminUserCardFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUserCardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

