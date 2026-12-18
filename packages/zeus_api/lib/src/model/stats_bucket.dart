//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stats_bucket.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StatsBucket {
  /// Returns a new [StatsBucket] instance.
  StatsBucket({

    required  this.from,

    required  this.revenue,

    required  this.energyWh,

    required  this.sessions,
  });

      /// Начало часа
  @JsonKey(
    
    name: r'from',
    required: true,
    includeIfNull: false,
  )


  final DateTime from;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'revenue',
    required: true,
    includeIfNull: false,
  )


  final int revenue;



  @JsonKey(
    
    name: r'energyWh',
    required: true,
    includeIfNull: false,
  )


  final int energyWh;



      /// Завершённые зарядки
  @JsonKey(
    
    name: r'sessions',
    required: true,
    includeIfNull: false,
  )


  final int sessions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StatsBucket &&
      other.from == from &&
      other.revenue == revenue &&
      other.energyWh == energyWh &&
      other.sessions == sessions;

    @override
    int get hashCode =>
        from.hashCode +
        revenue.hashCode +
        energyWh.hashCode +
        sessions.hashCode;

  factory StatsBucket.fromJson(Map<String, dynamic> json) => _$StatsBucketFromJson(json);

  Map<String, dynamic> toJson() => _$StatsBucketToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

