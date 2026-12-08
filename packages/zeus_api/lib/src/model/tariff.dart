//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tariff.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Tariff {
  /// Returns a new [Tariff] instance.
  Tariff({

    required  this.pricePerKwh,

     this.idleFeePerMinute,
  });

      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'pricePerKwh',
    required: true,
    includeIfNull: false,
  )


  final int pricePerKwh;



      /// Сумма в тиынах (KZT × 100)
          // minimum: 0
  @JsonKey(
    
    name: r'idleFeePerMinute',
    required: false,
    includeIfNull: false,
  )


  final int? idleFeePerMinute;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Tariff &&
      other.pricePerKwh == pricePerKwh &&
      other.idleFeePerMinute == idleFeePerMinute;

    @override
    int get hashCode =>
        pricePerKwh.hashCode +
        idleFeePerMinute.hashCode;

  factory Tariff.fromJson(Map<String, dynamic> json) => _$TariffFromJson(json);

  Map<String, dynamic> toJson() => _$TariffToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

